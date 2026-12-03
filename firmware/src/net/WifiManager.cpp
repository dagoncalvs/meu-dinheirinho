#include "net/WifiManager.h"
#include "config.h"
#include "secrets.h"
#include "storage/DeviceStore.h"
#include <WiFi.h>
#include <DNSServer.h>
#include <WebServer.h>
#include "net/ApiClient.h"

// Quanto esperar por uma conexão NOVA antes de declarar que não vai entrar.
// Vale só para credencial que nunca funcionou: rede conhecida que caiu é
// tratada como queda temporária, não como senha errada.
static const unsigned long TIMEOUT_CONEXAO_MS = 20000;

// Rede que JÁ funcionou e sumiu por tanto tempo deixou de ser queda passageira:
// é mudança de senha ou mudança de casa. Cinco minutos passa longe de um
// roteador reiniciando e longe de uma oscilação de energia curta.
static const unsigned long TIMEOUT_REDE_SUMIU_MS = 5UL * 60UL * 1000UL;

// Associado a uma rede que NUNCA levou até o servidor. É o caso de escolher a
// rede errada no portal: do ponto de vista do Wi-Fi está tudo certo, e nada
// funciona. Três minutos dão folga para o NTP, o DNS e algumas tentativas.
static const unsigned long TIMEOUT_REDE_SEM_SAIDA_MS = 3UL * 60UL * 1000UL;

// Antes de varrer, dá um tempo para a reconexão simples funcionar: a maior
// parte das quedas volta em segundos e varrer à toa só atrasa isso.
static const unsigned long ESPERA_ANTES_DE_VARRER_MS = 30000;

// Com o portal no ar o rádio continua em AP_STA, então dá para seguir tentando
// a rede gravada em segundo plano. É o que faz o portal se fechar sozinho
// quando a energia volta e o roteador sobe de novo.
static const unsigned long RETRY_NO_PORTAL_MS = 30000;

// Folga entre responder ao navegador e derrubar o AP. Sem ela o celular
// perderia a resposta no meio e o responsável veria "não foi possível acessar".
static const unsigned long FOLGA_RESPOSTA_MS = 1500;

static DNSServer s_dns;
static WebServer s_http(80);

static WifiManager::Estado s_estado = WifiManager::Estado::SemCredencial;
static String s_ssid, s_pass;
static String s_nomePortal, s_senhaPortal;
static bool s_portal = false;
static bool s_recebeu = false;
static bool s_estavaConectado = false;
static bool s_subiu = false;
static bool s_caiu = false;
// Enquanto for falso, uma falha significa "credencial não presta" e abre o
// portal. Depois da primeira conexão bem-sucedida, qualquer queda é só queda:
// roteador reiniciando não pode jogar a criança num portal de configuração.
static bool s_jaConectou = false;
static unsigned long s_ultimaTentativa = 0;
static unsigned long s_inicioTentativa = 0;
static unsigned long s_pararPortalEm = 0;
static bool s_varrendoProcurandoRede = false;
static unsigned long s_conectadoDesde = 0;

// ---------------------------------------------------------------------------
// Página do portal. Inline e pequena: o ESP32 serve isso da própria flash, e
// cada byte aqui é byte que falta para o resto do firmware.
// ---------------------------------------------------------------------------
static const char PAGINA[] PROGMEM = R"HTML(<!doctype html>
<html lang="pt-BR"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Cofrinho</title><style>
body{font-family:system-ui,sans-serif;margin:0;background:#F4F6FB;color:#15223B}
.c{max-width:420px;margin:0 auto;padding:24px}
h1{font-size:22px;margin:0 0 4px}p{color:#6B7A90;font-size:14px;margin:0 0 20px}
label{display:block;font-size:13px;font-weight:700;margin:16px 0 6px}
input,select{width:100%;box-sizing:border-box;padding:13px;font-size:16px;
border:1.5px solid #E7EBF1;border-radius:12px;background:#fff}
button{width:100%;margin-top:22px;padding:15px;font-size:16px;font-weight:700;
color:#fff;background:#2563EB;border:0;border-radius:14px}
#m{margin-top:16px;padding:12px;border-radius:12px;font-size:14px;display:none}
.ok{background:#E5F6EC;color:#12A150}.err{background:#FCE9EA;color:#E5484D}
</style></head><body><div class="c">
<h1>Conectar o cofrinho</h1>
<p>Escolha a rede Wi-Fi da sua casa.</p>
<form id="f">
<label for="s">Rede</label>
<select id="s"><option value="">Procurando redes...</option></select>
<div id="o" style="display:none">
<label for="n">Nome da rede</label>
<input id="n" type="text" autocomplete="off" autocapitalize="none" spellcheck="false">
</div>
<label for="p">Senha do Wi-Fi</label>
<input id="p" type="password" autocomplete="off">
<button type="submit">Conectar</button>
</form>
<div id="m"></div>
</div><script>
function msg(t,c){var m=document.getElementById('m');m.textContent=t;m.className=c;m.style.display='block'}
var S=document.getElementById('s'),O=document.getElementById('o'),N=document.getElementById('n');
function outra(){var o=document.createElement('option');o.value='__outra';
 o.textContent='Outra rede (digitar o nome)';S.appendChild(o)}
function sync(){O.style.display=S.value==='__outra'?'block':'none'}
S.addEventListener('change',sync);
// A varredura leva alguns segundos. Pedir uma vez so e desistir deixava a
// lista vazia quando a pagina abria rapido demais, e o usuario sem saida alem
// de digitar o nome. Entao insiste ate vir alguma coisa.
function carregar(tentativa){
 fetch('/scan').then(r=>r.json()).then(function(l){
  if(!l.length && tentativa < 10){setTimeout(function(){carregar(tentativa+1)},2000);return}
  S.innerHTML='';
  l.forEach(function(r){var o=document.createElement('option');o.value=r.n;o.textContent=r.n;S.appendChild(o)});
  // Sempre presente: rede oculta, rede fora de alcance na hora da varredura e
  // roteador pessoal do celular (que desliga quando o celular entra aqui) so
  // conseguem ser configurados digitando o nome.
  outra();
  if(!l.length){S.value='__outra';msg('Nenhuma rede encontrada. Digite o nome.','err')}
  sync();
 }).catch(function(){
  if(tentativa < 10){setTimeout(function(){carregar(tentativa+1)},2000);return}
  S.innerHTML='';outra();S.value='__outra';sync();
  msg('Nao consegui listar as redes. Digite o nome.','err')});
}
carregar(0);
document.getElementById('f').addEventListener('submit',function(e){
 e.preventDefault();
 var nome=S.value==='__outra'?N.value.trim():S.value;
 if(!nome){msg('Escolha ou digite o nome da rede.','err');return}
 var d=new URLSearchParams();d.append('ssid',nome);d.append('senha',document.getElementById('p').value);
 fetch('/salvar',{method:'POST',body:d}).then(function(r){
  if(r.ok){msg('Pronto! Pode fechar e voltar para o seu Wi-Fi. O cofrinho vai conectar sozinho.','ok')}
  else{msg('Nao consegui salvar. Tente de novo.','err')}
 }).catch(function(){msg('Nao consegui salvar. Tente de novo.','err')});
});
</script></body></html>)HTML";

static String sufixoDoMac() {
  uint8_t mac[6];
  WiFi.macAddress(mac);
  char buf[5];
  snprintf(buf, sizeof(buf), "%02X%02X", mac[4], mac[5]);
  return String(buf);
}

static void aoPedirPagina() {
  s_http.send_P(200, "text/html; charset=utf-8", PAGINA);
}

/** Lista das redes vistas. Varredura assíncrona: nunca trava o loop. */
static void aoPedirScan() {
  int n = WiFi.scanComplete();
  if (n == WIFI_SCAN_FAILED) {
    WiFi.scanNetworks(true);
    s_http.send(200, "application/json", "[]");
    return;
  }
  if (n == WIFI_SCAN_RUNNING) {
    s_http.send(200, "application/json", "[]");
    return;
  }

  String json = "[";
  // Mais de 20 redes não cabem na cabeça de ninguém e incham a resposta.
  int limite = n > 20 ? 20 : n;
  for (int i = 0; i < limite; i++) {
    String nome = WiFi.SSID(i);
    if (nome.length() == 0) continue;   // rede oculta: não dá para escolher
    nome.replace("\\", "\\\\");
    nome.replace("\"", "\\\"");
    if (json.length() > 1) json += ",";
    json += "{\"n\":\"" + nome + "\"}";
  }
  json += "]";
  s_http.send(200, "application/json", json);
  // O resultado FICA em cache: a pagina consulta de 2 em 2 segundos ate vir
  // lista, e apagar aqui faria a lista piscar entre cheia e vazia.
}

static void aoSalvar() {
  String ssid = s_http.arg("ssid");
  String senha = s_http.arg("senha");
  if (ssid.length() == 0) {
    s_http.send(400, "text/plain", "sem rede");
    return;
  }

  DeviceStore::setWifi(ssid, senha);
  DeviceStore::marcarSeedWifiUsado();
  // Rede nova: o que o servidor respondeu na rede anterior não diz nada sobre
  // esta. Sem isto, uma rede ruim herdaria o "já funcionou" da rede boa.
  ApiClient::esquecerContato();
  s_ssid = ssid;
  s_pass = senha;
  s_recebeu = true;
  // O AP cai depois da resposta chegar ao celular, não antes.
  s_pararPortalEm = millis() + FOLGA_RESPOSTA_MS;
  Serial.printf("[wifi] credenciais recebidas para \"%s\"\n", ssid.c_str());
  s_http.send(200, "text/plain", "ok");
}

/** Qualquer outra URL vira a página: é isso que faz o celular abrir sozinho. */
static void aoNaoEncontrar() {
  s_http.sendHeader("Location", "http://" + WiFi.softAPIP().toString() + "/", true);
  s_http.send(302, "text/plain", "");
}

static void conectar() {
  WiFi.mode(WIFI_STA);
  WiFi.begin(s_ssid.c_str(), s_pass.c_str());
  s_estado = WifiManager::Estado::Conectando;
  s_inicioTentativa = millis();
  s_ultimaTentativa = millis();
  Serial.printf("[wifi] conectando em \"%s\" (nao-bloqueante)\n", s_ssid.c_str());
}

namespace WifiManager {

  void begin() {
    if (DeviceStore::hasWifi()) {
      s_ssid = DeviceStore::getWifiSsid();
      s_pass = DeviceStore::getWifiPass();
      Serial.println("[wifi] credenciais lidas do NVS");
    } else if (!DeviceStore::seedWifiUsado() && strlen(WIFI_SSID) > 0) {
      // Semente de prototipagem, uma vez só. Depois que o portal gravar algo,
      // a marca impede o secrets.h de ressuscitar a rede antiga.
      s_ssid = WIFI_SSID;
      s_pass = WIFI_PASSWORD;
      DeviceStore::setWifi(s_ssid, s_pass);
      DeviceStore::marcarSeedWifiUsado();
      Serial.println("[wifi] semeado do secrets.h -> NVS (so na 1a vez)");
    }

    if (s_ssid.length() == 0) {
      s_estado = Estado::SemCredencial;
      Serial.println("[wifi] sem rede configurada; o portal e o caminho");
      return;
    }
    conectar();
  }

  Estado estado() { return s_estado; }
  bool isConnected() { return WiFi.status() == WL_CONNECTED; }
  bool temCredenciais() { return s_ssid.length() > 0; }
  String redeConfigurada() { return s_ssid; }
  bool portalAtivo() { return s_portal; }
  String nomeDoPortal() { return s_nomePortal; }
  String senhaDoPortal() { return s_senhaPortal; }

  bool recebeuCredenciais() {
    bool v = s_recebeu;
    s_recebeu = false;
    return v;
  }

  void iniciarPortal() {
    if (s_portal) return;

    s_nomePortal = "Cofrinho-" + sufixoDoMac();

    // Sorteada UMA vez e guardada no NVS. Sortear a cada abertura parecia mais
    // seguro e era um desastre de uso: na primeira tentativa o celular entra e
    // memoriza a rede; se a configuração falha, o portal reabre com senha nova,
    // o celular tenta com a antiga e falha sem dizer nada. A pessoa vê "a
    // página não abre" e não tem como adivinhar que precisa esquecer a rede.
    //
    // Guardá-la não enfraquece nada: ela aparece escrita na tela do cofrinho,
    // então quem alcança o aparelho já a tem. O que importa é não ser
    // derivável do nome da rede, e um sorteio guardado não é.
    s_senhaPortal = DeviceStore::getSenhaPortal();
    if (s_senhaPortal.length() != 8) {
      char senha[9];
      snprintf(senha, sizeof(senha), "%08u", (unsigned)(esp_random() % 100000000u));
      s_senhaPortal = senha;
      DeviceStore::setSenhaPortal(s_senhaPortal);
    }

    // AP_STA e não AP puro: o rádio precisa conseguir varrer as redes da casa
    // para montar a lista enquanto serve o portal.
    WiFi.mode(WIFI_AP_STA);
    WiFi.softAP(s_nomePortal.c_str(), s_senhaPortal.c_str());
    delay(100);   // o softAP leva alguns ms para subir o IP

    s_dns.setErrorReplyCode(DNSReplyCode::NoError);
    s_dns.start(53, "*", WiFi.softAPIP());   // tudo aponta para o cofrinho

    s_http.on("/", aoPedirPagina);
    s_http.on("/scan", aoPedirScan);
    s_http.on("/salvar", HTTP_POST, aoSalvar);
    s_http.onNotFound(aoNaoEncontrar);
    s_http.begin();

    WiFi.scanNetworks(true);
    s_portal = true;
    Serial.printf("[wifi] portal no ar: rede \"%s\" em %s\n",
                  s_nomePortal.c_str(), WiFi.softAPIP().toString().c_str());
  }

  void pararPortal() {
    if (!s_portal) return;
    s_varrendoProcurandoRede = false;
    s_http.stop();
    s_dns.stop();
    WiFi.softAPdisconnect(true);
    WiFi.mode(WIFI_STA);
    s_portal = false;
    Serial.println("[wifi] portal encerrado");
  }

  void esquecerCredenciais() {
    DeviceStore::clearWifi();
    DeviceStore::marcarSeedWifiUsado();
    s_ssid = "";
    s_pass = "";
    s_jaConectou = false;
    s_conectadoDesde = 0;
    ApiClient::esquecerContato();
    WiFi.disconnect(true);
    s_estado = Estado::SemCredencial;
    Serial.println("[wifi] credenciais apagadas");
  }

  void tick() {
    if (s_portal) {
      s_dns.processNextRequest();
      s_http.handleClient();

      if (s_pararPortalEm != 0 && millis() >= s_pararPortalEm) {
        s_pararPortalEm = 0;
        pararPortal();
        conectar();
        return;
      }

      // Portal aberto não quer dizer desistir da rede gravada: se ela voltar
      // (energia restabelecida, roteador de pé), o cofrinho entra sozinho e
      // fecha o portal. Sem isto, uma queda longa deixaria a tela de
      // configuração no ar para sempre, mesmo com a casa já conectada.
      if (s_ssid.length() > 0 && s_pararPortalEm == 0) {
        if (isConnected()) {
          Serial.println("[wifi] a rede gravada voltou; fechando o portal");
          pararPortal();
          return;
        }
        // Nao durante uma varredura: iniciar associacao no meio dela mata o
        // resultado, e a lista de redes do portal e mais importante agora do
        // que reconectar sozinho na rede antiga.
        if (millis() - s_ultimaTentativa >= RETRY_NO_PORTAL_MS &&
            WiFi.scanComplete() != WIFI_SCAN_RUNNING) {
          s_ultimaTentativa = millis();
          WiFi.begin(s_ssid.c_str(), s_pass.c_str());
        }
      }
      return;
    }

    bool agora = isConnected();

    if (agora != s_estavaConectado) {
      s_estavaConectado = agora;
      if (agora) {
        s_subiu = true;
        s_jaConectou = true;
        s_conectadoDesde = millis();
        s_estado = Estado::Conectado;
        Serial.print("[wifi] conectado! IP: ");
        Serial.println(WiFi.localIP());
      } else {
        s_caiu = true;
        s_estado = Estado::Conectando;
        s_inicioTentativa = millis();
        Serial.println("[wifi] caiu; vou tentar reconectar");
      }
    }

    if (agora) {
      // Rede associada que nunca falou com o servidor: é rede errada, rede de
      // visitante, repetidor sem saída ou portal de autenticação de prédio. O
      // portal volta como saída, porque daqui ninguém sai sem ele.
      //
      // A condição é "NUNCA respondeu nesta rede", e não "parou de responder",
      // de propósito: se a rede já funcionou e o servidor caiu, o problema é
      // nosso e não da casa da criança — jogar todos os cofrinhos num portal
      // de configuração durante uma queda do backend seria muito pior que a
      // própria queda.
      if (!ApiClient::servidorJaRespondeu() && s_conectadoDesde != 0 &&
          millis() - s_conectadoDesde >= TIMEOUT_REDE_SEM_SAIDA_MS) {
        Serial.printf("[wifi] associado em \"%s\" ha 3 min sem alcancar o servidor; abrindo o portal\n",
                      s_ssid.c_str());
        iniciarPortal();
      }
      return;
    }

    // Credencial que nunca funcionou e estourou o tempo: é senha errada ou
    // rede que não existe. Só nesse caso o portal volta sozinho.
    if (!s_jaConectou && s_estado == Estado::Conectando &&
        millis() - s_inicioTentativa >= TIMEOUT_CONEXAO_MS) {
      s_estado = Estado::Falhou;
      Serial.printf("[wifi] nao entrei em \"%s\"; reabrindo o portal\n", s_ssid.c_str());
      iniciarPortal();
      return;
    }

    // A rede gravada simplesmente NÃO EXISTE aqui? Então não há o que esperar.
    // É o caso de levar o cofrinho para outra casa: ficar cinco minutos
    // tentando associar numa rede que não está no ar deixa a criança olhando
    // uma tela de dados velhos, parecendo quebrada.
    //
    // Varrer é seguro porque o portal se cura sozinho: se o motivo era um
    // roteador reiniciando, a rede volta, o portal percebe e se fecha.
    if (s_jaConectou && millis() - s_inicioTentativa >= ESPERA_ANTES_DE_VARRER_MS) {
      int n = WiFi.scanComplete();
      if (!s_varrendoProcurandoRede && n != WIFI_SCAN_RUNNING) {
        WiFi.scanDelete();
        WiFi.scanNetworks(true);
        s_varrendoProcurandoRede = true;
      } else if (s_varrendoProcurandoRede && n >= 0) {
        bool achou = false;
        for (int i = 0; i < n && !achou; i++) achou = (WiFi.SSID(i) == s_ssid);
        WiFi.scanDelete();
        s_varrendoProcurandoRede = false;
        if (!achou) {
          Serial.printf("[wifi] \"%s\" nao esta no ar aqui; abrindo o portal\n",
                        s_ssid.c_str());
          iniciarPortal();
          return;
        }
        // A rede está no ar e mesmo assim não entrei: pode ser senha trocada ou
        // sinal ruim. Aí vale insistir até o prazo longo antes de incomodar.
        s_varrendoProcurandoRede = false;
      }
    }

    // Rede que funcionava e não volta há muito tempo: o portal entra como
    // saída, sem apagar nada. As credenciais continuam gravadas e sendo
    // tentadas em segundo plano — se a rede voltar, o portal se fecha.
    if (s_jaConectou && millis() - s_inicioTentativa >= TIMEOUT_REDE_SUMIU_MS) {
      Serial.println("[wifi] rede conhecida fora do ar ha 5 min; abrindo o portal");
      iniciarPortal();
      return;
    }

    // Reconexão espaçada. Sem o intervalo, com o LVGL girando o loop centenas
    // de vezes por segundo, isso viraria uma enxurrada de WiFi.reconnect().
    if (millis() - s_ultimaTentativa >= WIFI_RETRY_MS) {
      s_ultimaTentativa = millis();
      WiFi.reconnect();
    }
  }

  bool conectouAgora() {
    bool v = s_subiu;
    s_subiu = false;
    return v;
  }

  bool caiuAgora() {
    bool v = s_caiu;
    s_caiu = false;
    return v;
  }
}
