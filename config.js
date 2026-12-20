/* Configuração da nuvem (Supabase).
   Enquanto os dois campos estiverem vazios, o app funciona em "modo deste aparelho"
   (dados salvos só no navegador). Preencha com a URL e a chave "anon public"
   do projeto Supabase para ligar o login e a nuvem.
   A chave anon é pública por natureza: quem protege os dados são as regras (RLS)
   do arquivo supabase/schema.sql. */
window.WSB_CONFIG = {
  supabaseUrl: 'https://maawtkigxhcbqyjbqgbg.supabase.co',
  supabaseKey: 'sb_publishable_sWpgTsB4CwPNAMAzZqTaeA_sFbvvo_U'
};
