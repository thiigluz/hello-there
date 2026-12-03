# NutriConta iOS

Aplicativo nativo para iPhone desenvolvido em SwiftUI (iOS 17+).

## Recursos
- Captura de foto pela câmera ou seleção da biblioteca usando PhotosUI.
- Reconhecimento visual local com Apple Vision.
- Identificação aproximada de alimentos conhecidos e valores médios de calorias por 100 g.
- Ajuste manual da porção em gramas e cálculo estimado.
- Fotos analisadas localmente no dispositivo; não são enviadas para um servidor.

## Abrir no Xcode
1. Abra o Xcode no macOS.
2. Crie um novo projeto iOS App chamado **NutriConta**, com Interface **SwiftUI** e Language **Swift**.
3. Substitua o arquivo principal do app por `NutriContaApp.swift` e adicione `ContentView.swift`.
4. Configure o deployment target como iOS 17 ou superior.
5. Use o conteúdo de `Info.plist` para as permissões de câmera e biblioteca.
6. Selecione um simulador ou iPhone e execute.

> Este repositório contém os fontes SwiftUI. A geração de um binário iOS e a publicação na App Store exigem Xcode em um Mac e uma conta Apple Developer.

## Limitações da estimativa
O framework Vision classifica o conteúdo visual; ele não mede peso, volume, óleo, molhos ou ingredientes ocultos. A lista de correspondência e os valores nutricionais são aproximações e precisam ser validados e ampliados antes de uma versão comercial. O usuário deve revisar a identificação e a porção.
