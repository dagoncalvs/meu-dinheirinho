#pragma once
// =============================================================================
// secrets.example.h — MODELO versionado. Copie para secrets.h e preencha.
//
//   cp include/secrets.example.h include/secrets.h
//
// secrets.h está no .gitignore e NUNCA deve ir pro Git.
// =============================================================================

// --- Wi-Fi (usado como fallback/prototipagem; o ideal é gravar no NVS) -------
#define WIFI_SSID     "SUA_REDE_WIFI"
#define WIFI_PASSWORD "SUA_SENHA_WIFI"

// --- Token de dispositivo (Seção 3 do guia) ----------------------------------
// Obtido UMA vez no pareamento: POST /criancas/{id}/dispositivos -> { "token": "..." }
// Em prototipagem, cole aqui. Em produção NUNCA hardcode — vem via NVS.
// Deixe "" pra forçar leitura do NVS.
#define DEVICE_TOKEN  ""
