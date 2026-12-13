set clipboard=unnamedplus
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

" nnoremap f :call FonInput()<CR>
nnoremap i v
vnoremap n <Esc>:q!<CR>
vnoremap ; <Esc>
inoremap ; <Esc>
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
inoremap <Tab>c ""<Left>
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
inoremap <Tab>u ;
inoremap <Tab>n \
inoremap <Tab>m \|
inoremap <Tab>b !
inoremap <Tab><Tab> <Right>
nnoremap u "+yy
nnoremap w "+p
vnoremap u "+y<Esc>
vnoremap w "+p<Esc>
nnoremap <BS> u
nnoremap <Space> <C-r>
set nowrap
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set autoindent
set smartindent
set ignorecase
set nocompatible
filetype plugin indent on
syntax on
nnoremap s :w!<CR>
nnoremap x dd
nnoremap p <Up>
nnoremap o <Down>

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
    normal! V
    call cursor(l:end_line, 1)
endfunction

nnoremap f :call RangeJumpOrSelectWithSpace()<CR>
