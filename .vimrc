set clipboard=unnamedplus
set nowrap
set expandtab
set tabstop=2
set shiftwidth=2
set softtabstop=2
set autoindent
set smartindent
set ignorecase
set nocompatible
set foldmethod=indent
set foldlevel=0
filetype plugin indent on
function! FonInput()
    let l:text = ''

    echo 'fon: '

    while 1
        let l:key = getcharstr()

        if l:key ==# "\<CR>"
            break
        elseif l:key ==# "\<BS>"
            let l:text = strcharpart(l:text, 0, strchars(l:text) - 1)
        elseif l:key ==# 'l'
            let l:text .= '1'
        elseif l:key ==# 'k'
            let l:text .= '2'
        else
            let l:text .= l:key
        endif

        redraw
        echo 'fon: ' . l:text
    endwhile

    echo 'Contenido del input: ' . l:text
endfunction
set foldtext='\ '
set fillchars+=fold:\
" nnoremap f :call FonInput()<CR>
nnoremap i v
nnoremap a i
vnoremap n <Esc>:q!<CR>
function! ResetDefault()
    nnoremap <BS> u
    nnoremap <Space> <C-r>
    vnoremap <BS> <Esc><C-d>v
    vnoremap <Space> <Esc><C-u>v
    echo "reset"
endfunction

inoremap ; <Esc>:call ResetDefault()<CR>
nnoremap ; <Esc>:call ResetDefault()<CR>
vnoremap ; <Esc>:call ResetDefault()<CR>
vnoremap <BS> <Esc><C-d>v
vnoremap <Space> <Esc><C-u>v
inoremap <Tab>d =
inoremap <Tab>a :
inoremap <Tab>s .
inoremap <Tab>f /
inoremap <Tab>w ,
inoremap <Tab>e $
inoremap <Tab>r ()<Left>
inoremap <Tab>z <><Left>
inoremap <Tab>x &
inoremap <Tab>h ""<Left>
inoremap <Tab>i +
inoremap <Tab>t *
inoremap <Tab>v -
inoremap <Tab>k _
inoremap <Tab>q #
inoremap <Tab>y %
inoremap <Tab>l ''<Left>
inoremap <Tab>j {}<Left>
inoremap <Tab>g ``<Left>
inoremap <Tab>p []<Left>
inoremap <Tab>oq @
inoremap <Tab>ok __
inoremap <Tab>oa ::
inoremap <Tab>oz <<
inoremap <Tab>om <Esc>viwUea
inoremap <Tab>u ;
inoremap <Tab>n \
inoremap <Tab>m \|
inoremap <Tab>b !
nnoremap u "+yy
nnoremap w "+p
vnoremap u "+y<Esc>
vnoremap w "+p<Esc>
nnoremap <BS> u
nnoremap <Space> <C-r>
filetype plugin indent on
syntax on
nnoremap s :w!<CR>
nnoremap x "_dd
nnoremap r dd
nnoremap p <Up>
nnoremap o <Down>
nnoremap q zc
nnoremap z zo
vnoremap q <Esc>zM
vnoremap z <Esc>zR

vnoremap d <Esc>$
vnoremap c <Esc>^
function! SmartSplitBlock()
    let l:indent = matchstr(getline('.'), '^\s*')
    let l:col = col('.')

    " parte izquierda y derecha
    let l:left  = getline('.')[0 : l:col-2]
    let l:right = getline('.')[l:col-1 :]

    " reemplazar línea actual
    call setline('.', l:left)

    " insertar abajo
    call append(line('.'), [
                \ l:indent . repeat(' ', &shiftwidth),
                \ l:indent . l:right
                \ ])

    " mover cursor al bloque
    call cursor(line('.')+1, len(l:indent)+&shiftwidth+1)

    startinsert
endfunction
inoremap <Tab><Space> <Esc>o
inoremap <Tab><CR> <Esc><Right>:call SmartSplitBlock()<CR>

function! ModeIdentation()
  vnoremap <Space> >gv
  vnoremap <BS> <gv
endfunction
function! RangeJumpOrSelectWithSpace() abort
    let l:first = line('w0')
    let l:last  = line('w$')
    let l:labels = split('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ', '\zs')
    let l:map = {}

    let l:id = 1
    let l:i = 0

    " 1. Limpiar signs anteriores
    execute 'sign unplace * group=jumpgroup'

    " 2. Dibujar letras guía EN PANTALLA primero
    for l:num in range(l:first, l:last)
        if l:i >= len(l:labels)
            break
        endif

        if foldclosed(l:num) != -1
            continue
        endif

        let l:char = l:labels[l:i]

        execute 'sign define JumpSign' . l:i .
                    \ ' text=' . l:char .
                    \ ' texthl=Search'

        execute 'sign place ' . l:id .
                    \ ' line=' . l:num .
                    \ ' name=JumpSign' . l:i .
                    \ ' group=jumpgroup buffer=' . bufnr('%')

        let l:map[l:char] = l:num

        let l:id += 1
        let l:i += 1
    endfor

    " 3. Leer caracteres en vivo:
    "    - ENTER convierte el carácter a la izquierda en MAYÚSCULA
    "    - ESPACIO acepta y ejecuta
    "    - ESC cancela
    let l:buffer = ''
    while 1
        redraw
        echohl Question
        echon 'Letras (ENTER=MAYÚS, ESPACIO=aceptar, ESC=cancelar): '
        echohl Search
        echon l:buffer
        echohl None

        let l:c = getchar()

        if type(l:c) == type(0)
            " ESC -> limpiar guías y cancelar
            if l:c == 27
                execute 'sign unplace * group=jumpgroup'
                redraw
                echo ''
                return
            endif

            " ESPACIO -> aceptar lo escrito y salir del bucle
            if l:c == 32
                break
            endif

            " ENTER -> convertir el último carácter (a la izquierda) a mayúscula
            let l:ch = nr2char(l:c)
            if l:c == 13 || l:ch ==# "\<CR>"
                if !empty(l:buffer)
                    let l:len = strlen(l:buffer)
                    let l:prefix = strpart(l:buffer, 0, l:len - 1)
                    let l:last_ch = toupper(strpart(l:buffer, l:len - 1, 1))
                    let l:candidate = l:prefix . l:last_ch

                    " Solo aplicar si la mayúscula existe en el mapa de guías
                    if has_key(l:map, l:last_ch)
                        let l:buffer = l:candidate
                    endif
                endif
                continue
            endif

            " BACKSPACE -> borrar última letra
            if l:c == 127 || l:ch ==# "\<BS>"
                if !empty(l:buffer)
                    let l:buffer = strpart(l:buffer, 0, strlen(l:buffer) - 1)
                endif
                continue
            endif

            " Solo añadir si es una etiqueta válida del mapa (máximo 2 caracteres)
            if has_key(l:map, l:ch) && strlen(l:buffer) < 2
                let l:buffer .= l:ch
            endif
        endif
    endwhile

    " 4. Limpiar las guías una vez aceptado con Espacio
    execute 'sign unplace * group=jumpgroup'
    redraw
    echo ''

    if empty(l:buffer)
        return
    endif

    " 5. Ejecutar salto o selección según 1 o 2 letras
    let l:key1 = strpart(l:buffer, 0, 1)
    if !has_key(l:map, l:key1)
        return
    endif

    let l:start_line = l:map[l:key1]

    " Si solo hay 1 letra -> saltar
    if strlen(l:buffer) == 1
        execute l:start_line
        return
    endif

    " Si hay 2 letras -> seleccionar rango visual
    let l:key2 = strpart(l:buffer, 1, 1)
    if !has_key(l:map, l:key2)
        execute l:start_line
        return
    endif

    let l:end_line = l:map[l:key2]

    if l:start_line > l:end_line
        let [l:start_line, l:end_line] = [l:end_line, l:start_line]
    endif

    call cursor(l:start_line, 1)
    call ModeIdentation()
    normal! V
    call cursor(l:end_line, 1)
endfunction

nnoremap f :call RangeJumpOrSelectWithSpace()<CR>

function! FinalizarInput()
    " Guardar la primera línea en una variable global
    let g:input_resultado = getline(1)
    let @/ = g:input_resultado
    nnoremap <BS> n
    nnoremap <Space> N
    q!
      
endfunction

" Guardar la posición actual en la marca 'a'
nnoremap d ma
nnoremap c :call ModeIdentation()<CR>V`a

function! ModoBuscarOn()
    nnoremap <BS> n
    nnoremap <Space> N
    echo "buscar on"
endfunction
function! ModoBlink()
    nnoremap <BS> e
    nnoremap <Space> ge
    echo "modo blink"
endfunction
vnoremap t <Esc>:call ModoBuscarOn()<CR>
vnoremap v y/<C-r>"<CR>:call ModoBuscarOn()<CR>

function! BuscarMode_full()
    botright 1new
    file [Buscar:]
    setlocal buftype=nofile
    setlocal bufhidden=wipe
    setlocal noswapfile
    setlocal nobuflisted

    inoremap <buffer> <CR> <Esc>:call FinalizarInput()<CR>
    startinsert
endfunction
function! BuscarMode()
    botright 1new
    file [Buscar:]
    setlocal buftype=nofile
    setlocal bufhidden=wipe
    setlocal noswapfile
    setlocal nobuflisted

    inoremap <buffer> <Space> <Esc>:call FinalizarInput()<CR>
    startinsert
endfunction
nnoremap j :call BuscarMode()<CR>
vnoremap j <Esc>:call BuscarMode()<CR>
nnoremap e <Esc>:call ModoBlink()<CR>
"nnoremap e <Esc>:call BuscarMode_full()<CR>
vnoremap m <Esc>:call BuscarMode()<CR>
function! ResetNumberMap()
    iunmap l
    iunmap k
    iunmap j
    iunmap p
    iunmap o
    iunmap u
    iunmap n
    iunmap m
    iunmap b
    iunmap g
    iunmap a
    echo "salio modo numero "
endfunction
    
function! NumberMode()
    inoremap l 1
    inoremap k 2
    inoremap j 3
    inoremap p 4
    inoremap o 5
    inoremap u 6
    inoremap n 7
    inoremap m 8
    inoremap b 9
    inoremap g 0
    inoremap a <Esc>:call ResetNumberMap()<CR>a
    echo "modo numero "
endfunction
inoremap ` <Esc>:call NumberMode()<CR>a
nnoremap ` a
nnoremap g<Space> :
nnoremap l :Ex<CR>
inoremap <CR> <Esc>vUa

" plugins 
call plug#begin('~/.vim/plugged')

Plug 'liuchengxu/vim-clap', { 'do': ':Clap install-binary!' }

call plug#end()
" Buffers abiertos
nnoremap bm :Clap buffers<CR>

" Historial de archivos recientes
nnoremap k :Clap history<CR>
vnoremap m "_d
vnoremap r <Del>
nnoremap n viw
nnoremap <CR>b gg
nnoremap <CR>m G
nnoremap bf ggVG
function! RaizGitArchivoActual()
  let l:dir_archivo = expand('%:p:h')
  if empty(l:dir_archivo) || !isdirectory(l:dir_archivo)
    return ''
  endif

  let l:cmd = 'git -C ' . shellescape(l:dir_archivo) . ' rev-parse --show-toplevel 2>/dev/null'
  let l:salida = systemlist(l:cmd)

  if v:shell_error != 0 || empty(l:salida)
    return ''
  endif

  return l:salida[0]
endfunction
function! ObtenerValorJson(ruta, clave)
  if !filereadable(a:ruta)
    echoerr "No se puede leer el archivo: " . a:ruta
    return v:null
  endif

  let l:contenido = join(readfile(a:ruta), "\n")
  let l:datos = json_decode(l:contenido)

  if type(l:datos) != v:t_dict
    echoerr "El JSON raíz no es un objeto/diccionario"
    return v:null
  endif

  if !has_key(l:datos, a:clave)
    echoerr "La clave no existe: " . a:clave
    return v:null
  endif

  return l:datos[a:clave]
endfunction
function! ObtenerValorMarkdown(clave, subclave)
    let l:dir_vimrc = fnamemodify($MYVIMRC, ':p:h')
    let l:archivo = l:dir_vimrc . '/data_vimrc.md'

    if !filereadable(l:archivo)
        return ''
    endif

    let l:lineas = readfile(l:archivo)
    let l:en_seccion = 0
    let l:en_subclave = 0

    for l:linea in l:lineas
        let l:limpia = substitute(l:linea, '^\s\+\|\s\+$', '', 'g')

        if l:limpia =~# '^##\s\+'
            let l:titulo = substitute(l:limpia, '^##\s\+', '', '')
            let l:en_seccion = (l:titulo ==# a:clave)
            let l:en_subclave = 0
            continue
        endif

        if l:en_seccion && l:limpia =~# '^###\s\+'
            let l:sub = substitute(l:limpia, '^###\s\+', '', '')
            let l:en_subclave = (l:sub ==# a:subclave)
            continue
        endif

        if l:en_subclave && !empty(l:limpia)
            return l:limpia
        endif
    endfor

    return ''
endfunction
let g:buffer_task = v:null
let g:dir = v:null
let g:cmd = v:null
let g:play = v:null
function! Switch_task()
    if g:buffer_task is v:null
        let g:dir = ObtenerValorMarkdown("current-path-task" , "path")
        let g:cmd = ObtenerValorMarkdown("current-path-task" , "cmd")
        let g:play = ObtenerValorMarkdown("current-path-task" , "play")
        echo "new task"
        execute 'term ++curwin'
        let l:cd_cmd ='cd ' . g:dir . ' && ' . g:cmd
        call feedkeys(cd_cmd . " \r", 'n')
    else
        execute 'buffer! ' . g:buffer_task
        call feedkeys('i', 'n')
        call feedkeys(g:cmd . " \r", 'n')
        echo "back task"
    endif
    return
endfunction
function! Current_task_cmd()
    call feedkeys('i', 'n')
    call feedkeys(g:cmd . " \r", 'n')
    return
endfunction

function! Current_task_play()
    call feedkeys('i', 'n')
    call feedkeys(g:play . " \r", 'n')
    return
endfunction

function! Switch_current_task()
    execute 'buffer! ' . g:buffer_task
    echo "back task"
    call feedkeys('i', 'n')
    return
endfunction
nnoremap h :let g:buffer_code = bufnr('%')<CR>:call Switch_task()<CR>
vnoremap h <Esc>:let g:buffer_code = bufnr('%')<CR>:call Switch_current_task()<CR>
tnoremap k <C-\><C-n>:let g:buffer_task = bufnr('%')<CR>:execute 'buffer! ' . g:buffer_code<CR>
tnoremap j <C-\><C-n>:let g:buffer_task = bufnr('%')<CR>:call Current_task_cmd()<CR>
tnoremap c <C-\><C-n>:let g:buffer_task = bufnr('%')<CR>:call Current_task_play()<CR>
tnoremap ; <C-\><C-n>


function! CrearInputFile()
    " 1. Crear la ventana
    botright 1new
    
    file [Nuevo\ Archivo\ Netrw]
    " 3. Configuración de comportamiento del buffer actual (la nueva ventana)
    setlocal buftype=nofile
    setlocal bufhidden=wipe
    setlocal noswapfile
    setlocal nobuflisted

    inoremap <buffer> <Space> <Esc>:call FinalizarInput()<CR>:call NetrwCreateFile()<CR>
    
    " 4. Entrar en modo insertar automáticamente
    startinsert
endfunction

function! NetrwCreateFile()
    let l:name = g:input_resultado
    if empty(l:name)
        return
    endif

    " Quitar espacios accidentales al inicio/final
    let l:name = trim(l:name)
    if empty(l:name)
        return
    endif

    let l:is_dir = 0
    if l:name =~# '[/\\]$'
        let l:is_dir = 1
        " Quitar la barra final para normalizar la ruta
        let l:name = substitute(l:name, '[/\\]\+$', '', '')
    endif

    if empty(l:name)
        return
    endif

    let l:path = b:netrw_curdir . '/' . l:name

    if l:is_dir
        " Crear carpeta (y padres si escribes por ejemplo a/b/c/)
        if !isdirectory(l:path)
            call mkdir(l:path, 'p')
        endif
    else
        " Asegurar que exista el directorio padre si escribes subcarpeta/archivo.txt
        let l:parent = fnamemodify(l:path, ':h')
        if !empty(l:parent) && !isdirectory(l:parent)
            call mkdir(l:parent, 'p')
        endif

        " Crear archivo vacío
        call writefile([], l:path)
    endif

    " Refrescar netrw
    edit
endfunction

function! NetrwCopyFullPath()
    let l:file = netrw#Call('NetrwGetWord')
    if empty(l:file)
        return
    endif

    " Construir la ruta completa
    let l:fullpath = fnamemodify(b:netrw_curdir . '/' . l:file, ':p')

    " Si es carpeta y termina en /, puedes dejarla o quitarla (aquí la dejamos limpia)
    if isdirectory(l:fullpath) && l:fullpath !=# '/'
        let l:fullpath = substitute(l:fullpath, '[/\\]\+$', '', '')
    endif

    " Copiar al registro por defecto y al portapapeles del sistema
    let @" = l:fullpath
    if has('clipboard')
        let @+ = l:fullpath
    endif

    echo 'Copiado: ' . l:fullpath
endfunction
autocmd FileType netrw nnoremap <buffer> e :call CrearInputFile()<CR>
autocmd FileType netrw nnoremap <buffer> q :bd<CR>
autocmd FileType netrw nnoremap <buffer> o <Down>
autocmd FileType netrw nnoremap <buffer> p k
autocmd FileType netrw nmap <buffer> z D
autocmd FileType netrw nnoremap <buffer> <silent> a :call NetrwCopyFullPath()<CR>
let g:netrw_banner = 0

syntax on
set termguicolors
colorscheme mariana

" git tool - vim
function! RemoveLastChar(str)
    let chars = split(a:str, '\zs')
    if !empty(chars)
        call remove(chars, -1)
    endif
    return join(chars, '')
endfunction
function! OpenExplorerInNewTab()
    let l:dir = expand('%:p:h')

    tabnew
    execute 'Ex ' . fnameescape(l:dir)
endfunction

function! CrearInput()
    " 1. Crear la ventana
    botright 1new
    
    " 2. Configuración de comportamiento
    setlocal buftype=nofile
    setlocal bufhidden=wipe
    setlocal noswapfile
    
    " 3. Mapear la tecla Space solo para este búfer
    " Usamos <buffer> para que el espacio siga funcionando normal fuera de aquí
    inoremap <buffer> <Space> <Esc>:call FinalizarInput()<CR>:call RangeJumpOrSelect()<CR>
    
    " 4. Entrar en modo insertar automáticamente
    startinsert
endfunction

function! FuzzyScore(word, query)
    let l:query = tolower(a:query)
    let l:word = tolower(a:word)

    let score = 0
    let pos = 0
    let prev_idx = -2

    for c in split(l:query, '\zs')
        let pos = match(l:word, c, pos)

        if pos < 0
            return -1
        endif

        " Coincidencia consecutiva
        if pos == prev_idx + 1
            let score += 10
        else
            let score += 1
        endif

        " Bonificación al inicio de una palabra
        if pos == 0 || l:word[pos - 1] =~ '\s'
            let score += 8
        endif

        let prev_idx = pos
        let pos += 1
    endfor

    return score
endfunction

function! InteractivePicker(nombres, titlex)
    let query = ''
    let selected_idx = 0

    let win_width = 45
    let win_height = 12
    let start_col = (&columns - win_width) / 2
    let start_line = (&lines - win_height) / 2

    let winid = popup_create(['Buscar: '], {
        \ 'line': start_line > 0 ? start_line : 1,
        \ 'col': start_col > 0 ? start_col : 1,
        \ 'minwidth': win_width,
        \ 'maxheight': win_height,
        \ 'padding': [0, 1, 0, 1],
        \ 'border': [1, 1, 1, 1],
        \ 'title': a:titlex,
        \ 'highlight' : 'MiniPickFloat',
        \ 'borderchars': ['─', '│', '─', '│', '┌', '┐', '┘', '└'],
        \ })

    " Forzar repintado inicial para asegurar que el popup aparezca inmediatamente
    redraw

    while 1
        let scored_results = []
        if empty(query)
            let scored_results = map(copy(a:nombres), '{"name": v:val, "score": 0}')
        else
            for nombre in a:nombres
                let s = FuzzyScore(nombre, query)
                if s >= 0
                    call add(scored_results, {'name': nombre, 'score': s})
                endif
            endfor
            call sort(scored_results, {a, b -> b.score - a.score})
        endif

        let results = map(copy(scored_results), 'v:val.name')

        if empty(results)
            let selected_idx = 0
            let display_list = ['', '[ No hay coincidencias ]']
        else
            if selected_idx >= len(results)
                let selected_idx = len(results) - 1
            endif
            if selected_idx < 0
                let selected_idx = 0
            endif
            
            let display_list = ['   ']
            for i in range(len(results))
                if i == selected_idx
                    call add(display_list, '> ' . results[i])
                else
                    call add(display_list, '  ' . results[i])
                endif
            endfor
        endif

        call popup_settext(winid, ['> ' . query . '_'] + display_list)
        
        if !empty(results)
            call win_execute(winid, 'call cursor(' . (selected_idx + 3) . ', 1)')
        endif

        " Repintar para reflejar cambios en tiempo real antes de esperar la siguiente tecla
        redraw

        let char = getchar()

        if char == "\<Esc>" || char == 27 || char == "\<C-c>"
            call popup_close(winid)
            return ''
        elseif char == "\<CR>" || char == 13
            call popup_close(winid)
            return !empty(results) ? results[selected_idx] : ''
        elseif char == "\<BS>" || char == "\<C-h>" || char == 8 || char == 127
            let query = RemoveLastChar(query)
        elseif char == "\<C-u>"
            let query = ''
        elseif char == "\<Down>" || char == "\<C-n>"
            if !empty(results) && selected_idx < len(results) - 1
                let selected_idx += 1
            endif
        elseif char == "\<Up>" || char == "\<C-p>"
            if !empty(results) && selected_idx > 0
                let selected_idx -= 1
            endif
        elseif type(char) == 0
            let str_char = nr2char(char)
            " Permitir caracteres imprimibles extendidos y ASCII (>= 32)
            if char >= 32
                let query .= str_char
            endif
        endif
    endwhile
endfunction
function! NewRama(git_root)
    botright 1new
    setlocal buftype=nofile	 
    setlocal bufhidden=wipe	 
    setlocal noswapfile
    let g:git_root = a:git_root
    inoremap <buffer> <Space> <Esc>:call CreateRamaGit()<CR>
    startinsert
endfunction

function! NewCommit(git_root)
    botright 1new
    setlocal buftype=nofile	 
    setlocal bufhidden=wipe	 
    setlocal noswapfile
    let g:git_root = a:git_root
    inoremap <buffer> <Space> <Esc>:call CreateCommitGit()<CR>
    startinsert
endfunction
function! CreateCommitGit()
    let l:git_root = substitute(g:git_root, '[\r\n]', '', 'g')
    let namerama = getline(1)
    q!
    call system('git -C ' . shellescape(l:git_root) . ' commit -am ' . namerama)
    echomsg "new commit creado : " . namerama
endfunction

function! CreateRamaGit()
    let l:git_root = substitute(g:git_root, '[\r\n]', '', 'g')
    let namerama = getline(1)
    q!
    call system('git -C ' . shellescape(l:git_root) . ' checkout -b ' . namerama)
    echomsg "nueva rama  creada : " . namerama
endfunction
function! GetGitFiles(git_root)
    "limpiar git_root
    let l:git_root = substitute(a:git_root, '[\r\n]', '', 'g')
    let l:raw_files = systemlist(
        \ 'git -C ' . shellescape(l:git_root) . ' ls-files'
        \ )

    if v:shell_error != 0
        echohl ErrorMsg
        echomsg a:git_root 
        echohl None
        return
    endif

    " Limpiar archivos
    let g:nombres_ls_git = filter(
        \ map(l:raw_files, 'trim(v:val)'),
        \ '!empty(v:val)'
        \ )

    if empty(g:nombres_ls_git)
        echomsg "No hay archivos seguidos por Git."
        return
    endif
    " creamos un picker para los git-ls
    let elegido = InteractivePicker(g:nombres_ls_git, ' Git ls files ')
    if !empty(elegido)
        call system('git -C ' . shellescape(l:git_root) . ' rm --cached ' . elegido)
        echomsg 'removido : ' . elegido
    endif
endfunction

" Función auxiliar para intentar cambiar de rama (soporta git switch y fallback a checkout)
function! TrySwitchBranch(git_root, branch_name)
    " Intentar con git switch
    let l:output = system('git -C ' . shellescape(a:git_root) . ' switch ' . shellescape(a:branch_name) . ' 2>&1')
    if v:shell_error == 0
        echomsg "Cambiado a la rama: " . a:branch_name
        return [1, ""]
    endif

    " Fallback a git checkout si git switch falla
    let l:output_checkout = system('git -C ' . shellescape(a:git_root) . ' checkout ' . shellescape(a:branch_name) . ' 2>&1')
    if v:shell_error == 0
        echomsg "Cambiado a la rama: " . a:branch_name
        return [1, ""]
    endif

    " Si ambos fallan, devolvemos el mensaje de error limpio
    return [0, substitute(l:output, '[\r\n]', ' ', 'g')]
endfunction

" Función principal para seleccionar y cambiar de rama (equivalente a on_select_branch)
function! GitSelectBranch(git_root,raw_branch)
    " 1. Limpiar el nombre de la rama (quitar '*' y espacios)
    let l:selected_branch = substitute(a:raw_branch, '\*', '', 'g')
    let l:selected_branch = substitute(l:selected_branch, '^\s*\(.\{-}\)\s*$', '\1', '')

    " Si es remota (ej. remotes/origin/feature), tomar solo la última parte
    if stridx(l:selected_branch, "remotes/") == 0
        let l:parts = split(l:selected_branch, "/")
        if len(l:parts) > 2
            let l:selected_branch = l:parts[-1]
        endif
    endif

    " 2. Intentar hacer el switch inicial
    let [l:success, l:error_msg] = TrySwitchBranch(a:git_root, l:selected_branch)

    if !l:success
        " 3. Verificar si el fallo es por cambios locales no guardados
        if stridx(l:error_msg, "would be overwritten") >= 0 || stridx(l:error_msg, "local changes") >= 0
            let l:choice = confirm("Los cambios locales serían sobrescritos. ¿Desea hacer un 'stash' y cambiar de rama?", "&Sí\n&No", 2)
            
            if l:choice == 1
                try
                    " 4. Hacer stash push
                    let l:stash_out = system('git -C ' . shellescape(a:git_root) . ' stash push -m "Auto-stash por Vimscript Git"')
                    if v:shell_error != 0
                        throw "Error al hacer stash: " . l:stash_out
                    endif

                    " 5. Reintentar switch
                    let [l:success_retry, l:err_retry] = TrySwitchBranch(a:git_root, l:selected_branch)
                    
                    if l:success_retry
                        " 6. Aplicar stash pop en la nueva rama
                        let l:pop_out = system('git -C ' . shellescape(a:git_root) . ' stash pop')
                        redraw!
                        echomsg "¡Cambiado a '" . l:selected_branch . "' y cambios restaurados con éxito!"
                    else
                        echohl ErrorMsg | echomsg "No se pudo cambiar de rama: " . l:err_retry | echohl None
                    endif
                catch
                    echohl ErrorMsg | echomsg v:exception | echohl None
                endtry
            endif
        else
            echohl ErrorMsg | echomsg "No se pudo cambiar de rama: " . l:error_msg | echohl None
        endif
    endif
endfunction

function! GetRamasGit(git_root)
    "limpiar git_root
    let l:git_root = substitute(a:git_root, '[\r\n]', '', 'g')
    let l:raw_files = systemlist(
        \ 'git -C ' . shellescape(l:git_root) . ' branch -a'
        \ )

    if v:shell_error != 0
        echohl ErrorMsg
        echomsg l:git_root 
        echohl None
        return
    endif

    " Limpiar archivos
    let g:nombres_ls_git = filter(
        \ map(l:raw_files, 'trim(v:val)'),
        \ '!empty(v:val)'
        \ )

    if empty(g:nombres_ls_git)
        echomsg "No hay archivos seguidos por Git."
        return
    endif
    " creamos un picker para los git-ls
    let elegido = InteractivePicker(g:nombres_ls_git, ' Git ls files ')
    if !empty(elegido)
        call GitSelectBranch(l:git_root , elegido)
    endif
endfunction

function! GitCommitLs(commit_hash, git_root)

    "limpiar git_root
    let l:git_root = substitute(a:git_root, '[\r\n]', '', 'g')
    let l:raw_files = systemlist(
        \ "git -C " . shellescape(l:git_root) . " show --name-only --pretty= " . a:commit_hash
        \ )

    if v:shell_error != 0
        echohl ErrorMsg
        echomsg l:git_root 
        echohl None
        return
    endif

    " Limpiar archivos
    let g:nombres_ls_git = filter(
        \ map(l:raw_files, 'trim(v:val)'),
        \ '!empty(v:val)'
        \ )

    if empty(g:nombres_ls_git)
        echomsg "No hay archivos seguidos por Git."
        return
    endif
    " creamos un picker para los git-ls
    let elegido = InteractivePicker(g:nombres_ls_git, ' ls Current Commit ')
    if !empty(elegido)
        echomsg elegido
    endif
endfunction

function! OpenFileAtCommit(commit_hash, git_root)
    " Guardar el tipo de archivo ANTES de cambiar de buffer
    let l:original_filetype = &filetype

    " Obtener la ruta del archivo actual
    let l:current_file = substitute(expand('%:p'), '[\r\n]', '', 'g')
    let l:current_dir = substitute(expand('%:p:h'), '[\r\n]', '', 'g')

    if empty(l:current_file)
        echohl ErrorMsg
        echomsg "No hay un archivo activo guardado en disco."
        echohl None
        return
    endif

    let l:git_root = substitute(a:git_root, '[\r\n]', '', 'g')

    " Obtener la ruta relativa dentro del repositorio
    let l:rel_path = substitute(
                \ l:current_file,
                \ '^' . escape(l:git_root, '\'),
                \ '',
                \ ''
                \ )

    " Eliminar / inicial si existe
    let l:rel_path = substitute(l:rel_path, '^/', '', '')

    " Verificar si el archivo existía en ese commit
    let l:check_file = system(
                \ 'git -C ' . shellescape(l:git_root)
                \ . ' cat-file -e '
                \ . shellescape(a:commit_hash . ':' . l:rel_path)
                \ . ' 2>/dev/null'
                \ )

    if v:shell_error != 0
        echohl ErrorMsg
        echomsg "El archivo no existía en el commit " . a:commit_hash . "."
        echohl None
        return
    endif

    " Obtener contenido del archivo
    let l:content = systemlist(
                \ 'git -C ' . shellescape(l:git_root)
                \ . ' show '
                \ . shellescape(a:commit_hash . ':' . l:rel_path)
                \ )

    if v:shell_error != 0
        echohl ErrorMsg
        echomsg "No se pudo leer el contenido del commit."
        echohl None
        return
    endif

    " Abrir nueva pestaña
    tabnew

    " Configurar como buffer temporal
    setlocal buftype=nofile
    setlocal bufhidden=hide
    setlocal noswapfile

    " Cargar contenido
    call setline(1, l:content)

    " Mantener el nombre original para preservar la extensión
    let l:file_basename = fnamemodify(l:current_file, ':t')

    execute 'file ' . fnameescape(
                \ l:file_basename . ' @ ' . a:commit_hash
                \ )

    " Restaurar filetype del archivo original
    if !empty(l:original_filetype)
        execute 'setlocal filetype=' . l:original_filetype
    endif

    " Forzar activación de syntax highlighting
    syntax enable

    " Solo lectura
    setlocal nomodifiable
    setlocal readonly

    echomsg "Archivo cargado con éxito para el commit: " . a:commit_hash
endfunction
function! RestoreAllAtCommit(commit_hash, git_root)
    " 1. Obtener la ruta del directorio actual y limpiarla
    let l:current_dir = substitute(expand('%:p:h'), '[\r\n]', '', 'g')

    let l:git_root = substitute(a:git_root, '[\r\n]', '', 'g')

    " 3. Cuadro de diálogo de confirmación (¡Peligro de sobrescritura masiva!)
    let l:choice = confirm("¿Estás seguro de restaurar TODO el proyecto al commit " . a:commit_hash . "? Se perderán los cambios no guardados en los archivos afectados.", "&Sí\n&No", 2)
    
    if l:choice != 1
        return
    endif

    " 4. Ejecutar git checkout para restaurar todo el directorio raíz con ese commit
    " Usamos '.' al final para indicar todo el repositorio
    let l:output = system('git -C ' . shellescape(l:git_root) . ' checkout ' . shellescape(a:commit_hash) . ' -- . 2>&1')

    if v:shell_error == 0
        echomsg "¡Proyecto restaurado por completo , recargue los buffers !"
    else
        let l:clean_error = substitute(l:output, '[\r\n]', ' ', 'g')
        echohl ErrorMsg | echomsg "Error Git: " . l:clean_error | echohl None
    endif
endfunction
function! GitCommitOptions(nombres, git_root, commit_hash)
    let elegido = InteractivePicker(a:nombres, ' Commit Option ')
    if !empty(elegido)
        if elegido == "ver files commit"
            call GitCommitLs(a:commit_hash,a:git_root)
        elseif elegido == "open commit in buffer"
            call OpenFileAtCommit(a:commit_hash,a:git_root)
        elseif elegido == "copy commit to current file"
            call RestoreFileAtCommit(a:commit_hash,a:git_root)
        elseif elegido == "copy commit to all files"
            call RestoreAllAtCommit(a:commit_hash,a:git_root)
        endif

    endif
endfunction
function! RestoreFileAtCommit(commit_hash, git_root)
    " 1. Obtener la ruta del archivo actual y limpiarla de saltos de línea
    let l:current_file = substitute(expand('%:p'), '[\r\n]', '', 'g')
    let l:current_dir = substitute(expand('%:p:h'), '[\r\n]', '', 'g')

    if empty(l:current_file)
        echohl ErrorMsg | echomsg "No hay un archivo activo guardado en disco." | echohl None
        return
    endif

    let l:git_root = substitute(a:git_root, '[\r\n]', '', 'g')

    let l:rel_path = substitute(l:current_file, '^' . l:git_root . '/', '', '')

    " 4. Ejecutar git checkout para traer la versión del commit al archivo actual
    let l:output = system('git -C ' . shellescape(l:git_root) . ' checkout ' . shellescape(a:commit_hash) . ' -- ' . shellescape(l:rel_path) . ' 2>&1')

    if v:shell_error == 0
        " 5. Recargar el archivo en Vim para que muestre el contenido actualizado del disco
        silent edit!
        echomsg "¡Current file actualizado con éxito al commit " . a:commit_hash . "!"
    else
        " Mostrar el error exacto si algo falla
        let l:clean_error = substitute(l:output, '[\r\n]', ' ', 'g')
        echohl ErrorMsg | echomsg "Error Git: " . l:clean_error | echohl None
    endif
endfunction
let g:commit_options= [
    \ 'ver files commit',
   \ 'open commit in buffer',
    \ 'copy commit to current file',
    \ 'copy commit to all files',
    \ ]

function! ShowCommits(git_root)
    "limpiar git_root
    let l:git_root = substitute(a:git_root, '[\r\n]', '', 'g')
    let l:raw_files = systemlist(
        \ "git -C " . shellescape(l:git_root) . " log --decorate --oneline | awk '/\\(/ {c++; if(c==2) exit} {print}'"
        \ )

    if v:shell_error != 0
        echohl ErrorMsg
        echomsg l:git_root 
        echohl None
        return
    endif

    " Limpiar archivos
    let g:nombres_ls_git = filter(
        \ map(l:raw_files, 'trim(v:val)'),
        \ '!empty(v:val)'
        \ )

    if empty(g:nombres_ls_git)
        echomsg "No hay archivos seguidos por Git."
        return
    endif
    " creamos un picker para los git-ls
    let elegido = InteractivePicker(g:nombres_ls_git, ' Commits Current Branch ')
    if !empty(elegido)
        let commit_hash = split(elegido)[0]
        call GitCommitOptions(g:commit_options,l:git_root , commit_hash)
    endif
endfunction
let g:git_commands = [
    \ 'ver ramas',
    \ 'ver commits',
    \ 'git ls',
    \ 'new rama',
    \ 'new commit',
    \ 'github',
    \ 'git add'
    \ ]
function! s:GitPush(git_root)
    " Obtener la rama actual
    let l:rama_actual = substitute(system('git -C ' . shellescape(a:git_root) . ' branch --show-current 2>/dev/null'), '^\s*\(.\{-}\)\s*$', '\1', '')
    if empty(l:rama_actual)
        " Fallback por si branch --show-current falla en versiones muy antiguas de git
        let l:rama_actual = substitute(system('git -C ' . shellescape(a:git_root) . ' symbolic-ref --short HEAD 2>/dev/null'), '^\s*\(.\{-}\)\s*$', '\1', '')
    endif
    let l:rama_actual = substitute(l:rama_actual, '[\r\n[:space:]]*$', '', 'g')

    if empty(l:rama_actual)
        echohl ErrorMsg | echomsg "No se pudo detectar la rama actual." | echohl None
        return
    endif

    " Ejecutar git push -u origin <rama>
    let l:output = system('git -C ' . shellescape(a:git_root) . ' push -u origin ' . shellescape(l:rama_actual) . ' 2>&1')
    if v:shell_error == 0
        redraw!
        echomsg "¡GitHub publicado con éxito en la rama '" . l:rama_actual . "'!"
    else
        let l:clean_error = substitute(l:output, '[\r\n]', ' ', 'g')
        echohl ErrorMsg | echomsg "Error al hacer push: " . l:clean_error | echohl None
    endif
endfunction

function! s:GitUrl(git_root)
    " Pedir el link usando la línea de comandos de Vim (equivalente a show_input_panel)
    let l:repo_url = input("Link de GitHub: ")
    redraw!

    if empty(l:repo_url)
        echomsg "Operación cancelada."
        return
    endif

    " Agregar el remote origin
    let l:output = system('git -C ' . shellescape(a:git_root) . ' remote add origin ' . shellescape(l:repo_url) . ' 2>&1')
    if v:shell_error == 0
        call s:GitPush(a:git_root)
    else
        let l:clean_error = substitute(l:output, '[\r\n]', ' ', 'g')
        echohl ErrorMsg | echomsg "Error al crear el remote: " . l:clean_error | echohl None
    endif
endfunction

function! GitGithubPublish(git_root)
    let l:git_root = substitute(a:git_root, '[\r\n]', '', 'g')

    " 1. Verificar si ya existe un remote 'origin'
    let l:resultado = substitute(system('git -C ' . shellescape(l:git_root) . ' remote get-url origin 2>/dev/null'), '^\s*\(.\{-}\)\s*$', '\1', '')

    if v:shell_error == 0 && !empty(l:resultado)
        " El remoto ya existe, mostrar cuadro de diálogo interactivo (confirm)
        let l:mensaje = "El remote 'origin' ya existe:\n" . l:resultado . "\n\n¿Deseas usar este link?"
        let l:choice = confirm(l:mensaje, "&Sí, usar este\n&No, cambiar", 1)

        if l:choice == 1
            " Usar el existente y hacer push
            call s:GitPush(l:git_root)
        else
            " Eliminar el remote actual para configurar uno nuevo
            let l:remove_out = system('git -C ' . shellescape(l:git_root) . ' remote remove origin 2>&1')
            if v:shell_error == 0
                call s:GitUrl(l:git_root)
            else
                echohl ErrorMsg | echomsg "Error al eliminar el remote anterior." | echohl None
            endif
        endif
    else
        " El remoto 'origin' no está configurado, pedir directamente el link
        call s:GitUrl(l:git_root)
    endif
endfunction
let g:git_rox = 'none'
function! GitAddNetwr()
    if g:git_rox == 'none'
        echomsg 'git root base = none'
    else 
        let l:pathx = expand('%:p:h')
        let l:select_file = l:pathx . '/' . expand('<cfile>')
        let l:git_root = substitute(g:git_rox, '[\r\n]', '', 'g')

        " Obtener la ruta relativa dentro del repositorio
        let l:rel_path = substitute(
                    \ l:select_file,
                    \ '^' . escape(l:git_root, '\'),
                    \ '',
                    \ ''
                    \ )

        let l:rel_path = substitute(l:rel_path, '^/', '', '')
        let l:output = system('git -C ' . shellescape(l:git_root) . ' add ' . l:rel_path)
        if v:shell_error == 0
            redraw!
            echomsg 'file agregado : ' . l:rel_path
        else
            let l:clean_error = substitute(l:output, '[\r\n]', ' ', 'g')
            echohl ErrorMsg | echomsg "Error al agregar: " . l:clean_error | echohl None
        endif
    endif
endfunction
autocmd FileType netrw nnoremap <buffer> k :call GitAddNetwr()<CR>

function! GitTools(nombres, git_root)
    let elegido = InteractivePicker(a:nombres, ' Git Tool')

    if !empty(elegido)
        if elegido == "git ls"
            call GetGitFiles(a:git_root)
        elseif elegido == "ver commits"
            call ShowCommits(a:git_root)
        elseif elegido == "ver ramas"
            call GetRamasGit(a:git_root)
        elseif elegido == "new commit"
            call NewCommit(a:git_root)
        elseif elegido == "github"
            call GitGithubPublish(a:git_root)
        elseif elegido == "git add"
            let g:git_rox = a:git_root
            echomsg 'add file "k" keymap'
            call OpenExplorerInNewTab()
        elseif elegido == "new rama"
            call NewRama(a:git_root)
        endif
    endif
endfunction

function! CheckAndInitGit()
    " Obtener el directorio del archivo actual
    let l:current_dir = expand('%:p:h')
    
    " Verificar si existe un repositorio git
    let l:git_root = system('git -C ' . shellescape(l:current_dir) . ' rev-parse --show-toplevel 2>/dev/null')
    let l:git_root = substitute(l:git_root, '^\s*\(.\{-}\)\s*$', '\1', '') " trim

    if empty(l:git_root)
        " Preguntar mediante un cuadro de confirmación
        let l:choice = confirm("No hay repositorio Git creado. ¿Desea inicializar Git?", "&Sí\n&No", 2)
        
        if l:choice == 1
            " Inicializar git
            call system('git -C ' . shellescape(l:current_dir) . ' init')
            call GitTools(g:git_commands, l:git_root)
            echomsg "Repositorio Git inicializado con éxito."
        endif
    else
        echomsg "Git root: " . l:git_root
        call GitTools(g:git_commands , l:git_root)
    endif
endfunction

nnoremap t :call CheckAndInitGit()<CR>

