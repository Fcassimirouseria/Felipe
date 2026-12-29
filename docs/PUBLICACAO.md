# Publicação na Google Play

Regras consultadas em 28/12/2026. Confira no Play Console antes de enviar, pois mudam.

## Pronto no projeto
- Sem anúncios, compras, cadastro, links externos ou SDKs de rastreamento.
- Manifesto de versão final do modelo Flutter sem permissões.
- Ícone provisório (`assets/imagens/icone/icone_512.png`).
- Configuração de assinatura (falta a sua chave).
- Rascunho de política de privacidade.

## Depende de você
1. **Conta de desenvolvedor** (play.google.com/console): taxa única de US$ 25 e verificação de identidade.
2. **Chave de assinatura** (guarde em dois lugares seguros e nunca envie ao GitHub):
   ```
   keytool -genkey -v -keystore %USERPROFILE%\capi-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   Crie `android/key.properties`:
   ```
   storePassword=SUA_SENHA
   keyPassword=SUA_SENHA
   keyAlias=upload
   storeFile=C:/Users/SEU_USUARIO/capi-upload.jks
   ```
3. **AAB:** `flutter build appbundle --release` →
   `build/app/outputs/bundle/release/app-release.aab`. Aumente o número após o `+` em
   `version:` no `pubspec.yaml` a cada envio.
4. **API alvo:** Android 16 (API 36) ou superior. O Flutter atual já usa 36.
5. **Teste fechado:** conta pessoal criada depois de 13/11/2023 precisa de pelo menos 12 testadores
   inscritos por 14 dias seguidos antes de pedir acesso à produção.
6. **Conteúdo do app:** política de privacidade publicada em um endereço na internet; anúncios: não;
   público-alvo: até 5 anos e 6 a 8 anos (cumprindo a Política para Famílias); Segurança dos dados:
   nenhum dado coletado; classificação etária: responder o questionário (esperado: Livre).
7. **Ficha da loja:** nome, descrição curta (80) e completa (4000), ícone 512x512, imagem de
   destaque 1024x500, capturas de celular e de tablet.

## Antes de publicar (pendências do produto)
- Concluir as etapas 2 a 11 ou publicar uma versão só de Cores **sem** os ícones "em breve".
- Testar em celular e tablet reais.
- Resolver a licença da voz e pesquisar o nome "Capi".
