# caloriasFit

Aplicativo Android em Flutter para registrar exercícios e alimentação offline. Os dados ficam no SQLite do aparelho.

## Recursos

- Dashboard com calorias consumidas, gastas, saldo do dia e progresso da ofensiva semanal.
- Registro e edição de exercícios de cardio e treino, com estimativa de gasto e ajuste manual.
- Refeições com vários alimentos, busca no catálogo local e cadastro manual.
- Perfil corporal opcional e meta semanal de treinos.
- Temas claro, escuro e seguir o sistema.
- Exportação e restauração de backup JSON local.
- Catálogo embarcado com 111 estimativas de kcal por 100 g/ml. Os números são aproximados; confira rótulos e ajuste quando necessário.

## Executar

Requisitos: Flutter SDK estável e Android SDK configurado.

```powershell
flutter pub get
flutter run
```

## Gerar APK

```powershell
flutter build apk --release
```

O APK é gerado em `build/app/outputs/flutter-apk/app-release.apk`.

Os detalhes de produto e decisões estão em [`PLANO_CALORIASFIT.md`](PLANO_CALORIASFIT.md); o progresso contínuo está em [`memoria.md`](memoria.md).
