# Dream Art Reserva — site com login, pagamento e aulas

Stack: **Supabase** (login, banco, capas) + **Mercado Pago** (Pix, cartão, boleto) + **Vercel** (hospedagem e funções).

## 1. Supabase (supabase.com, plano grátis serve para começar)
1. Crie um projeto. Em **SQL Editor**, cole o conteúdo de `supabase.sql` e clique em Run.
2. **Authentication > Providers**: ative *Email* (código OTP) e *Google* (crie o ID de cliente em console.cloud.google.com e cole). Para SMS, ative *Phone* e conecte um provedor (Twilio).
3. **Authentication > URL Configuration**: coloque o endereço do seu site em *Site URL*.
4. Em **Settings > API**, copie a *URL*, a chave *anon* e a chave *service_role*.
5. Edite `public/config.js` e cole URL e chave anon.

## 2. Mercado Pago (mercadopago.com.br/developers)
Crie uma aplicação (Checkout Pro) e copie o **Access Token** de produção.

## 3. Vercel (vercel.com)
Envie esta pasta (GitHub ou `vercel` no terminal) e cadastre as variáveis de ambiente:
`SUPABASE_URL`, `SUPABASE_SERVICE_ROLE`, `MP_ACCESS_TOKEN`, `SITE_URL` (ex.: https://seusite.com.br), `ADMIN_SIGNUP_CODE` (ex.: adm331).
Faça o deploy. Ajuste preços em `api/checkout.js` e em `public/index.html`.

## 4. Virar administrador
Entre no site, toque em **Sou administrador** e digite o código `ADMIN_SIGNUP_CODE`. O código fica só no servidor.

## Vídeos
Hospede em YouTube (não listado), Vimeo ou, para proteger só para assinantes, **Bunny Stream** / **Cloudflare Stream** (aceitam arquivos de 500 MB ou mais). No site, cole o link; a capa do YouTube é automática e, para os outros, envie uma imagem.

## Como funciona o acesso
Grátis: cria a assinatura "free". Mensal/anual: o site abre o checkout do Mercado Pago; ao aprovar, `api/webhook.js` ativa a assinatura por 1 mês ou 1 ano. As aulas só são lidas se a regra `has_access()` do banco permitir, então não dá para burlar pelo navegador.

## Fora desta versão
Termos de uso, privacidade, cookies e leis do PR (copiar do protótipo), renovação automática e e-mails de aviso.
