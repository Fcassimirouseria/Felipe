# Capi — Aprender Brincando

Jogos educativos em português do Brasil para crianças de 3 a 6 anos (Flutter, Android; preparado para iOS).

## Estado: Etapa 1 de 11

Pronto no código: tela inicial, mascote, navegação, módulo de **Cores** (conhecer, encontrar, pintar,
coisas coloridas, balões, misturar), estrelas, medalhas, conquistas, desbloqueio gradual,
adaptação de dificuldade, progresso salvo no aparelho e ajustes dos adultos (narração, efeitos,
volume, liberar tudo, apagar dados).

Ainda não existe: os outros 8 módulos (aparecem como "em breve") e os relatórios dos pais (Etapa 10).

## Jeito 1: gerar o APK pelo GitHub (sem instalar nada)

1. Crie um repositório **privado** no GitHub e envie o conteúdo desta pasta, incluindo `.github`
   (o GitHub Desktop facilita).
2. Abra a aba **Actions** > "Testar e gerar APK". Ele analisa, testa e compila.
3. Se ficar verde, baixe o arquivo `capi-apk` no fim da página, descompacte e passe o APK para o celular.
4. No celular, abra o APK e permita instalar de fonte desconhecida.

Se ficar vermelho, copie a mensagem de erro e envie para corrigirmos.

Esse APK é assinado com uma chave de teste temporária: para instalar uma versão nova, pode ser
preciso desinstalar a anterior (o progresso se perde). Não serve para a loja.

## Jeito 2: no seu Windows

1. Instale o Git, o Flutter (canal stable, https://docs.flutter.dev/get-started/install/windows)
   e o Android Studio. No Android Studio, instale o Android SDK e o "SDK Command-line Tools".
2. No terminal: `flutter doctor --android-licenses` e depois `flutter doctor` até o item Android ficar ok.
3. No celular: Configurações > Sobre o telefone > toque 7 vezes em "Número da versão";
   ative a "Depuração USB" e conecte o cabo.
4. Na pasta do projeto:

```
dart run ferramentas/preparar_plataformas.dart
flutter pub get
flutter test
flutter run
```

APK de teste: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`.

No VS Code, instale a extensão Flutter e abra a pasta. No Android Studio, o plugin Flutter.

## Onde fica cada coisa

| Pasta | Conteúdo |
|---|---|
| `lib/core` | áudio, progresso, aprendizagem, recompensas, ajustes, navegação, tema |
| `lib/widgets` | componentes reutilizáveis (botões, mascote, grade, comemoração) |
| `lib/features` | telas: início, cores, conquistas, adultos |
| `assets` | desenhos (PNG) e áudios (MP3) |
| `design/svg` | desenhos em vetor |
| `ferramentas` | geradores de desenhos, falas e efeitos; preparo do Android/iOS |
| `test` | testes de lógica e de telas |
| `docs` | publicação e privacidade |

As pastas `android/` e `ios/` são criadas pelo script, com a versão atual do seu Flutter.

## Referência pedagógica

A BNCC (Educação Infantil) é usada como referência, em especial os campos "Traços, sons, cores e
formas" e "Escuta, fala, pensamento e imaginação". Não há homologação nem certificação.

## Verificações feitas (28/12/2026)

- Análise estática (`dart analyze` com as regras flutter_lints) contra o código do Flutter 3.47.9
  e do audioplayers 6.8.1: sem problemas.
- 10 testes de lógica executados com um executor simplificado: passaram.
- Script de plataformas executado contra os modelos do Flutter, com um `flutter create` simulado.
- Desenhos conferidos visualmente; efeitos sem saturação.

**Não feitos:** compilação do APK, testes de telas (`test/app_test.dart`), execução em aparelho,
reprodução e escuta do áudio, desempenho, iOS.

## Problemas e limites conhecidos

- Voz sintética masculina (Piper "faber"), ainda não avaliada de ouvido. Para trocar, substitua os
  MP3 em `assets/audio/voz` mantendo os nomes.
- Licença da voz: o conjunto em português é CC0, mas o modelo foi ajustado a partir da voz em inglês
  "lessac", cujos dados têm termos próprios. Confira antes de vender ou grave com uma pessoa.
- Só três desenhos para pintar; a pintura não é salva (salvar desenhos é da Etapa 9).
- O identificador `br.com.felipecassimiro.capi_aprender` é provisório: decida antes de publicar.
- "Capi" é um nome provisório, sem pesquisa de marca.
