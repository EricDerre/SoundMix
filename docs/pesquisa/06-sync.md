# 06 — Conversa entre PC e celular (sincronização)

## Objetivos

- Descobrir automaticamente o outro aparelho na mesma rede e parear com segurança uma única vez.
- Sincronizar playlists, favoritos, histórico e contagens, presets de EQ e tema, análises e marcações do Studio.
- Transferir músicas (sob demanda ou espelhando pastas).
- Controle remoto (o celular controla o player do PC e vice-versa).
- Delegar tarefas pesadas do celular para o PC: separar stems, analisar, baixar.

## Arquitetura proposta

| Camada | Escolha |
|---|---|
| Descoberta | mDNS/DNS-SD com `bonsoir` 7.x (Android NSD + Windows) + multicast UDP como reserva (como faz o LocalSend) + QR/IP manual |
| Transporte | Servidor HTTP(S) + WebSocket dentro dos dois apps (`shelf`) |
| Segurança | TLS com certificado autoassinado e *pinning* da impressão digital trocada no pareamento (mesmo modelo do LocalSend) |
| Pareamento | O PC mostra um QR (ID do aparelho + impressão digital + token de uso único); o celular escaneia |
| Dados | SQLite (`drift`) em cada aparelho; sincronização por **registro de operações** com relógio lógico híbrido (HLC), para juntar mudanças sem conflito |
| Arquivos | Transferência por hash de conteúdo, com retomada (HTTP Range) |
| Fora de casa | Tailscale (plano pessoal gratuito — confirmar) funciona como rede local, sem código extra |

O **LocalSend** é a melhor referência: protocolo aberto e documentado (v2.1; descoberta multicast + REST; porta padrão 53317), com implementações MIT em Rust, Go e Python.

## Riscos

- Redes com isolamento de clientes (Wi-Fi de visitas, alguns roteadores de operadora) bloqueiam a descoberta → QR/IP manual.
- O Android pode encerrar o servidor em segundo plano → manter o servidor ativo com o app aberto ou durante reprodução/sincronização (serviço em primeiro plano que já existirá).
- O Firewall do Windows pergunta na primeira vez → liberar para "rede privada".

## Spike S6 (antes da Fase 5)

Descoberta com `bonsoir` entre o seu celular e o PC na sua rede + comportamento do Firewall.

## Fontes

- [Protocolo LocalSend](https://github.com/localsend/protocol) · [bonsoir](https://pub.dev/packages/bonsoir)
