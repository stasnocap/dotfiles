" Адаптер vim-dadbod для Informix через SQLLine и JDBC.
" Пароль берётся из URL, затем из IFX_PASSWORD, затем из файла с паролем.
" Настройки (необязательные):
"   g:informix_lib_dir        каталог с jar-файлами SQLLine и драйвера
"   g:informix_password_file  файл с паролем
"   g:informix_jdbc_params    параметры подключения JDBC
function! s:lib_dir() abort
  return expand(get(g:, 'informix_lib_dir', '~/.local/share/informix'))
endfunction

function! s:password() abort
  let file = expand(get(g:, 'informix_password_file', s:lib_dir() . '/password'))
  if !empty($IFX_PASSWORD) || !filereadable(file)
    return $IFX_PASSWORD
  endif
  return get(readfile(file), 0, '')
endfunction

function! s:cmd(url) abort
  let url = db#url#parse(a:url)
  let jdbc = 'jdbc:informix-sqli://' . url.host . ':' . get(url, 'port', '9088') . url.path
        \ . ':' . get(g:, 'informix_jdbc_params', 'DB_LOCALE=ru_ru.1251;DBDATE=dmy4.;DELIMIDENT=y')
  return ['java', '--enable-native-access=ALL-UNNAMED', '-Dorg.jline.terminal.dumb=true',
        \ '-cp', s:lib_dir() . '/*', 'sqlline.SqlLine',
        \ '-d', 'com.informix.jdbc.IfxDriver', '-u', jdbc,
        \ '-n', get(url, 'user', 'informix'),
        \ '-p', get(url, 'password', s:password()),
        \ '--showWarnings=false', '--maxWidth=10000']
endfunction

function! db#adapter#informix#interactive(url) abort
  return s:cmd(a:url)
endfunction

function! db#adapter#informix#input(url, in) abort
  return s:cmd(a:url) + ['--run=' . a:in]
endfunction

" Список таблиц и представлений для дерева dadbod-ui (без системных, у них tabid < 100).
function! db#adapter#informix#tables(url) abort
  let sql = "SELECT tabname FROM systables WHERE tabid >= 100 AND tabtype IN ('T', 'V') ORDER BY tabname"
  let out = db#systemlist(s:cmd(a:url) + ['--outputformat=csv', '--showHeader=false', '-e', sql])
  " Значения в CSV обёрнуты в одинарные кавычки, остальные строки вывода служебные
  return map(filter(out, {_, v -> v =~# "^'.*'\\s*$"}), {_, v -> trim(v[1:], " '\r")})
endfunction
