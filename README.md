# Gota a Gota

Aplicativo Flutter para acompanhar atitudes sustentáveis do dia a dia. A pessoa pode cadastrar atitudes, marcar as concluídas, removê-las pelo botão de lixeira com confirmação ou deslizando o item para a esquerda, e consultar seus pontos verdes.

## Funcionalidades

- Cadastro e conclusão de atitudes sustentáveis.
- Remoção individual com confirmação ou pelo gesto de deslizar.
- Persistência local da lista entre aberturas do aplicativo.
- Tela “Meu impacto”, com 10 pontos simbólicos por atitude concluída.

## Persistência

O app usa `shared_preferences` e a chave `eco_tasks_v1`. Cada atitude é convertida para JSON com seu texto e estado de conclusão. Ao abrir, o app lê a chave, decodifica a lista e recria as atitudes. Ao adicionar, concluir ou remover um item, grava novamente a lista atualizada. As etapas estão explicadas em comentários em português brasileiro no código de `lib/main.dart`.

## Gerar o APK Android

Requisitos: Flutter, Java e Android SDK instalados e configurados.

Na pasta deste projeto, execute:

```powershell
flutter pub get
flutter build apk --release
```

O Flutter cria o APK em `build/app/outputs/flutter-apk/app-release.apk`. No Windows, o script `build_apk.ps1` também pode compilar o release e copiar o APK para a pasta acima deste projeto.

## Executar a versão web

Com o Chrome instalado, execute:

```powershell
flutter run -d chrome
```

Para gerar os arquivos web de produção, use `flutter build web --release`; a saída fica em `build/web`.

## Observação sobre os pontos

Os pontos verdes são simbólicos e servem como incentivo. Eles não representam uma medição científica de economia de água, energia ou emissões.

