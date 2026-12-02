# Assídua — aplicação móvel

Aplicação Flutter (GetX) da plataforma **Assídua**: o contínuo/secretaria percorre as aulas a decorrer, confirma presenças e regista as faltas dos professores. As faltas ficam no servidor e aparecem logo no site da escola.

## Ligar ao servidor

A app usa a API do projeto `gestao-escolar` (documentação em `gestao-escolar/docs/API.md`).

```bash
# Telemóvel/emulador a apontar para o servidor (IP do computador na rede da escola)
flutter run --dart-define=API_URL=http://192.168.1.10:3000

# Sem API_URL: emulador Android -> http://10.0.2.2:3000 ; web/desktop -> <anfitrião>:3000
flutter run

# Demonstração, sem servidor (dados simulados e hora fixa: quinta, 24 set · 09:10)
flutter run --dart-define=DEMO=true
```

Entre com uma conta criada no site da escola em **Utilizadores** (qualquer perfil; o Contínuo só tem acesso à app).

## O que vem do servidor

| Na app | API |
|---|---|
| Login, sessão guardada (30 dias), identidade da escola (nome, logótipo, cor) | `POST /api/login`, `GET /api/eu` |
| Tempos do dia e horário semanal | `GET /api/tempos`, `GET /api/horarios` |
| Motivos de falta | `GET /api/motivos` |
| Faltas da semana (atualizadas a cada 2 min e ao puxar a página para baixo) | `GET /api/faltas?de=&ate=` |
| Marcar falta | `POST /api/faltas` (um `409` "já registada" conta como gravado) |
| Desfazer / repor uma falta | `DELETE /api/faltas/:id` (últimos 7 dias, não justificadas) |

As **presenças confirmadas** não existem na API: servem de apoio a quem faz a ronda e ficam guardadas só neste telemóvel, durante a semana.

Se o servidor recusar o token (expirou, conta ou escola desativada), a app volta ao login.

## Rede

- Android: permissão `INTERNET` e `usesCleartextTraffic` (para `http://` na rede da escola) em `android/app/src/main/AndroidManifest.xml`. Com HTTPS, retire `usesCleartextTraffic`.
- iOS: `NSAllowsLocalNetworking` em `ios/Runner/Info.plist` (só `http://` na rede local; na Internet use HTTPS).
- Web: o servidor responde com CORS na `/api` e nas imagens `/img`.

## Testes

```bash
flutter test
```

`test/api_integracao_test.dart` testa a integração com um servidor HTTP falso (login, horário, faltas, `409`, desfazer, erros, sessão expirada); os restantes usam o modo demonstração.

## Marca (ícone e abertura)

- Ícones de todas as plataformas e imagens do ecrã de abertura nativo são gerados por `gestao-escolar/tools/marca/gerar-icones.js` (`npm run marca:icones` nesse projeto). Não os edite à mão: altere o símbolo/cores e volte a gerar.
- Android: ícone adaptável em `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` (fundo `@color/marca_azul`); abertura em `drawable*/launch_background.xml` (≤ 11) e `values-v31/styles.xml` (12+).
- iOS: `ios/Runner/Base.lproj/LaunchScreen.storyboard` (fundo Azul Atlântico) + `LaunchImage`.
- Na app, a rota inicial `/` (`lib/modules/abertura`) continua a abertura nativa — o símbolo sobe e aparecem o nome e o slogan — e segue para o início (com sessão) ou para o login.
