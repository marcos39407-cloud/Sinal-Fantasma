# Sinal Fantasma

Site de analog horror e creepypasta em português, com visual de fita VHS e TV de tubo.

Página única em HTML, CSS e JavaScript puro, sem dependências nem build. As fontes (VT323 e Courier Prime) vêm do Google Fonts.

## Como usar

Abra o `index.html` no navegador.

## Categorias

O site tem três categorias: **Analog horror**, **Creepypasta** e **Comunidade**. Os botões da seção Categorias filtram a página. Cada seção diz a qual categoria pertence pelo atributo `data-cat` (`analog-horror`, `creepypasta` ou `comunidade`).

## Imagens das fichas

As imagens das fichas ficam na pasta `img/`. Para trocar uma, salve a nova imagem lá com o mesmo nome (por exemplo `img/slenderman.jpg`). A pasta `img` precisa ir junto para o GitHub.

## Comunidade

- **Publicar um relato no mural:** no `index.html`, procure `PARA PUBLICAR UM RELATO`. Tem um modelo pronto ali. Copie, cole logo abaixo do comentário e troque os textos.
- **Receber relatos por e-mail:** no final do `index.html`, troque `var EMAIL_ENVIO = '';` pelo e-mail que vai receber os envios. Se ficar vazio, o botão só copia o relato para a pessoa mandar para os ADMs.

## Publicar no GitHub Pages

1. Envie os arquivos para um repositório no GitHub.
2. Vá em Settings > Pages.
3. Em Source, escolha a branch `main` e a pasta `/ (root)`.
4. Salve. O site fica em `https://SEU-USUARIO.github.io/NOME-DO-REPO/`.

Todo o conteúdo é ficção original.
