# NutriConta iOS

Aplicativo nativo para iPhone em SwiftUI, com deployment target iOS 17+.

## Abrir
Abra `NutriConta.xcodeproj` no Xcode em um Mac, selecione um simulador ou iPhone e execute. O identificador do app é `br.com.thiagluz.nutriconta`.

## Fluxo atual
1. O usuário tira uma foto ou seleciona uma imagem da galeria.
2. O Apple Vision analisa a imagem localmente no iPhone.
3. O app compara os rótulos reconhecidos com um catálogo inicial de alimentos.
4. O usuário revisa os alimentos encontrados e ajusta a porção em gramas.
5. O app calcula uma estimativa de calorias usando valores médios por 100 g.

## Limitações importantes
Esta é uma primeira versão funcional/protótipo. O classificador genérico do Vision não é um modelo nutricional: pode não reconhecer pratos brasileiros, preparações com vários ingredientes ou alimentos pouco visíveis. Ele não mede peso, volume, óleo, molhos nem ingredientes ocultos. Por isso, os resultados são estimativas e a porção precisa ser conferida pelo usuário.

Para uma experiência de produção mais precisa, será necessário integrar um serviço/modelo especializado em reconhecimento de alimentos e estimativa de porções, ampliar e validar a base nutricional, além de definir o backend, custos, privacidade e política de retenção das fotos.

## Privacidade
No fluxo atual, a análise ocorre no dispositivo e as fotos não são enviadas a um servidor. As permissões de câmera e biblioteca estão declaradas em `NutriConta/Info.plist`.

## Publicação
A compilação, assinatura e publicação na App Store exigem Xcode em um Mac e uma conta Apple Developer.
