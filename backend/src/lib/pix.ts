// =============================================================================
// Montagem do BR Code PIX estático (padrão EMV(R) QRCPS-MPM adotado pelo BCB).
//
// Estático, e não dinâmico, por decisão de arquitetura: o QR aponta direto para
// a chave do responsável, o dinheiro vai de banco a banco e o sistema nunca
// custodia valor. A contrapartida é que NÃO existe confirmação automática —
// nenhum participante além do banco sabe que o pagamento ocorreu. Quem registra
// o depósito é o responsável, pelo app, o que é o mesmo ato de mediação
// parental que o resto do sistema já exige.
//
// O formato é TLV: cada campo é ID (2 dígitos) + TAMANHO (2 dígitos) + VALOR.
// =============================================================================

export type TipoChavePix = "CPF" | "CNPJ" | "EMAIL" | "TELEFONE" | "ALEATORIA";

const GUI_PIX = "br.gov.bcb.pix";

/** Monta um campo TLV. O tamanho é sempre 2 dígitos com zero à esquerda. */
function tlv(id: string, valor: string): string {
  const tamanho = valor.length.toString().padStart(2, "0");
  return `${id}${tamanho}${valor}`;
}

/**
 * CRC16/CCITT-FALSE: polinômio 0x1021, valor inicial 0xFFFF, sem reflexão e
 * sem XOR final. É calculado sobre a carga INTEIRA, já incluindo o "6304" do
 * próprio campo de CRC. Um CRC errado produz um QR que simplesmente não é lido,
 * sem nenhuma mensagem de erro — daí o cuidado aqui.
 */
export function crc16(carga: string): string {
  let crc = 0xffff;
  for (let i = 0; i < carga.length; i++) {
    crc ^= carga.charCodeAt(i) << 8;
    for (let bit = 0; bit < 8; bit++) {
      crc = crc & 0x8000 ? ((crc << 1) ^ 0x1021) & 0xffff : (crc << 1) & 0xffff;
    }
  }
  return crc.toString(16).toUpperCase().padStart(4, "0");
}

/**
 * Normaliza texto para os campos 59 (nome) e 60 (cidade): sem acentos, caixa
 * alta, apenas letras, dígitos e espaço. Acento e símbolo quebram a leitura em
 * parte dos aplicativos bancários.
 */
function normalizarTexto(texto: string, tamanhoMaximo: number): string {
  return texto
    .normalize("NFD")
    .replace(/[̀-ͯ]/g, "")
    .toUpperCase()
    .replace(/[^A-Z0-9 ]/g, "")
    .replace(/\s+/g, " ")
    .trim()
    .slice(0, tamanhoMaximo);
}

export interface DadosBrCode {
  chave: string;
  /** Nome do recebedor exibido no app de quem paga (campo 59, máx. 25). */
  nomeRecebedor: string;
  /** Cidade do recebedor (campo 60, máx. 15). */
  cidade: string;
  /**
   * Valor em centavos. Omitido por padrão: para presente de aniversário, quem
   * paga é que decide quanto. Fica disponível caso se queira fixar depois.
   */
  valorCentavos?: number;
}

export function montarBrCode(dados: DadosBrCode): string {
  const nome = normalizarTexto(dados.nomeRecebedor, 25) || "RECEBEDOR";
  const cidade = normalizarTexto(dados.cidade, 15) || "BRASIL";

  // Campo 26: conta do recebedor — identificador do arranjo + a chave.
  const contaRecebedor = tlv("00", GUI_PIX) + tlv("01", dados.chave);

  let carga =
    tlv("00", "01") + // formato da carga
    tlv("26", contaRecebedor) +
    tlv("52", "0000") + // categoria do estabelecimento: não informada
    tlv("53", "986"); // moeda: BRL (ISO 4217)

  if (dados.valorCentavos !== undefined && dados.valorCentavos > 0) {
    carga += tlv("54", (dados.valorCentavos / 100).toFixed(2));
  }

  carga +=
    tlv("58", "BR") +
    tlv("59", nome) +
    tlv("60", cidade) +
    // "***" é o identificador que o padrão reserva para "não especificado",
    // que é o caso de um QR estático reutilizável.
    tlv("62", tlv("05", "***"));

  // O "6304" entra ANTES do cálculo: o CRC cobre o próprio cabeçalho do campo.
  const comCabecalhoCrc = carga + "6304";
  return comCabecalhoCrc + crc16(comCabecalhoCrc);
}

/**
 * Versão reduzida da chave para exibir na tela do cofrinho. O QR já carrega a
 * chave inteira — isto é só para a criança e quem paga conferirem o destino
 * sem a tela virar um paredão de texto.
 */
export function mascararChave(tipo: TipoChavePix, chave: string): string {
  switch (tipo) {
    case "CPF":
      return `***.${chave.slice(3, 6)}.${chave.slice(6, 9)}-**`;
    case "CNPJ":
      return `**.${chave.slice(2, 5)}.${chave.slice(5, 8)}/****-**`;
    case "EMAIL": {
      const [usuario, dominio] = chave.split("@");
      const visivel = usuario.slice(0, 2);
      return `${visivel}${"*".repeat(Math.max(1, usuario.length - 2))}@${dominio}`;
    }
    case "TELEFONE":
      return `${chave.slice(0, 5)}*****${chave.slice(-2)}`;
    case "ALEATORIA":
      return `${chave.slice(0, 8)}…${chave.slice(-4)}`;
  }
}
