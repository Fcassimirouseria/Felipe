// Cria as pastas android/ e ios/ com a sua versão do Flutter e aplica os
// ajustes do app. Pode ser executado mais de uma vez.
//
//   dart run ferramentas/preparar_plataformas.dart
import 'dart:io';

/// ATENÇÃO: depois da primeira publicação na loja o identificador NÃO muda.
const organizacao = 'br.com.felipecassimiro';
const nomeDoApp = 'Capi';

const _tamanhos = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};

Future<void> main() async {
  if (!File('pubspec.yaml').existsSync()) {
    _falhar('Execute na pasta do projeto (onde está o pubspec.yaml).');
  }
  // O "flutter create" criaria um teste de exemplo que não vale para este app.
  final exemplo = File('test/widget_test.dart');
  final jaExistia = exemplo.existsSync();
  final r = await Process.start(
    'flutter',
    ['create', '--org', organizacao, '--project-name', 'capi_aprender',
     '--platforms=android,ios', '.'],
    runInShell: true, // necessário no Windows
    mode: ProcessStartMode.inheritStdio,
  );
  if (await r.exitCode != 0) _falhar('"flutter create" falhou.');
  if (!jaExistia && exemplo.existsSync()) exemplo.deleteSync();

  _trocar('android/app/src/main/AndroidManifest.xml',
      RegExp('android:label="[^"]*"'), 'android:label="$nomeDoApp"');
  _trocar('ios/Runner/Info.plist',
      RegExp(r'<key>CFBundleDisplayName</key>\s*<string>[^<]*</string>'),
      '<key>CFBundleDisplayName</key>\n\t<string>$nomeDoApp</string>');
  _icones();
  _assinatura();
  stdout.writeln('\nPronto! Agora rode: flutter run');
}

Never _falhar(String msg) {
  stderr.writeln('ERRO: $msg');
  exit(1);
}

void _trocar(String caminho, Pattern de, String para) {
  final f = File(caminho);
  final antes = f.readAsStringSync();
  if (!antes.contains(de)) _falhar('Não encontrei o trecho esperado em $caminho');
  f.writeAsStringSync(antes.replaceFirst(de, para));
}

void _icones() {
  for (final d in _tamanhos.keys) {
    File('ferramentas/icones/$d.png')
        .copySync('android/app/src/main/res/mipmap-$d/ic_launcher.png');
  }
}

/// Faz a versão de loja usar a sua chave quando existir android/key.properties.
/// Sem esse arquivo, assina com a chave de depuração (serve só para testes).
void _assinatura() {
  const caminho = 'android/app/build.gradle.kts';
  final f = File(caminho);
  var s = f.readAsStringSync();
  if (s.contains('key.properties')) return;
  const debug = 'signingConfig = signingConfigs.getByName("debug")';
  if (!s.contains(debug) || !s.contains('    buildTypes {')) {
    _falhar('Modelo do Gradle mudou. Configure a assinatura conforme docs/PUBLICACAO.md');
  }
  s = s.replaceFirst('    buildTypes {', '''
    val chaves = Properties()
    val arquivoDeChaves = rootProject.file("key.properties")
    if (arquivoDeChaves.exists()) {
        arquivoDeChaves.inputStream().use { chaves.load(it) }
        signingConfigs {
            create("release") {
                keyAlias = chaves.getProperty("keyAlias")
                keyPassword = chaves.getProperty("keyPassword")
                storeFile = file(chaves.getProperty("storeFile"))
                storePassword = chaves.getProperty("storePassword")
            }
        }
    }

    buildTypes {''');
  s = s.replaceFirst(debug,
      'signingConfig = signingConfigs.getByName(if (arquivoDeChaves.exists()) "release" else "debug")');
  // Dentro do Gradle, "java" significa outra coisa; por isso o import no topo.
  s = 'import java.util.Properties\n\n$s';
  f.writeAsStringSync(s);
}
