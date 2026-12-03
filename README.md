# NutriConta

Web app responsivo para registrar refeições com apoio de fotos e estimar calorias por porção.

## Publicação

O site é publicado pelo GitHub Actions / GitHub Pages a partir de `main`.
URL esperada: https://thiigluz.github.io/hello-there/

## Como funciona

- Envie uma foto da refeição usando a câmera ou a galeria do celular.
- Confirme o alimento na lista e informe a porção em gramas.
- O app calcula uma estimativa de calorias e atualiza o diário da sessão.

## Limitações importantes

A foto é exibida localmente e não é enviada para um servidor. Esta versão não identifica alimentos automaticamente por IA; a pessoa precisa selecionar o alimento. Os valores são médias aproximadas por 100 g e não substituem avaliação nutricional.

## Desenvolvimento

A versão web está no arquivo estático `index.html`. O projeto iOS permanece em `ios/`.
