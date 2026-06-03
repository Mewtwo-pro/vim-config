"gcolor thema 
set background=light
colorscheme wildcharm
"mysql consulta
nnoremap <F5> :term bash -c "mysql -u root -p'clavemanuel' < ~/Documents/javaProyect/mysql/consulta.sql"<CR>
"paraerrar el netrw  s con : ctrl + r  seguido :  q
nnoremap b <C-w>w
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
vnoremap x <Esc>:Ex<CR>
vnoremap b <Esc>:tabnew<CR>
tnoremap <silent> ;<Space> <Esc>:call append(line('.'), repeat(' ', indent('.')))<CR>ja
tnoremap <F1> <C-\><C-n>

set nowrap
vnoremap d <Esc>$
vnoremap s <Esc>0
vnoremap k <Esc>:History!<CR>
set foldmethod=indent
set foldlevel=0
set foldtext=CustomFoldText()
highlight Folded guibg=NONE guifg=NONE ctermbg=NONE ctermfg=NONE
function! CustomFoldText()
  return '--------------------------------------------'
endfunction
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
inoremap <Tab>g {}<Left>
inoremap <Tab>j ``<Left>
inoremap <Tab>p []<Left>
inoremap <Tab>o @
inoremap <Tab>u ;
inoremap <Tab>n \
inoremap <Tab>m \|
inoremap <Tab>b !
inoremap <Tab><Tab> <Right>
nnoremap <BS> u
nnoremap <Space> <C-r>
vnoremap m <DEL><Esc>
nnoremap ; :call ResetDefault()<CR>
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
inoremap <Tab><BS> <Esc>:call NumberMode()<CR>a

function! ResetDefault()
    nnoremap <BS> u
    nnoremap <Space> <C-r>
    echo "<BS>->undo, <Space>->redo"
endfunction

inoremap ; <Esc>:call ResetDefault()<CR>
vnoremap ; <Esc>:call ResetDefault()<CR>
nnoremap i v
      
vnoremap n <Esc>:q!<CR>
nnoremap s :w!<CR>
nnoremap x dd
nnoremap p <Up>
nnoremap o <Down>

tnoremap ;d =
tnoremap ;a :
tnoremap ;s .
tnoremap ;f /
tnoremap ;w ,
tnoremap ;e $
tnoremap ;r ()<Left>
tnoremap ;z <><Left>
tnoremap ;x &
tnoremap ;c ""<Left>
tnoremap ;i +
tnoremap ;t *
tnoremap ;v -
tnoremap ;k _
tnoremap ;q #
tnoremap ;y %
tnoremap ;l ''<Left>
tnoremap ;g {}<Left>
tnoremap ;j ``<Left>
tnoremap ;p []<Left>
tnoremap ;o @
tnoremap ;u ;
tnoremap ;n \
tnoremap ;m \|
tnoremap ;b !

nnoremap u "+yy
nnoremap w "+p
vnoremap u "+y<Esc>
vnoremap w "+p<Esc>

call plug#begin()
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
nnoremap n viw
nnoremap a i
inoremap <Tab><Space> <Esc>o
inoremap <Tab><CR> <Esc><Right>:call SmartSplitBlock()<CR>
nnoremap m :tabNext<CR>
call plug#begin()
Plug 'prabirshrestha/asyncomplete.vim'
Plug 'junegunn/fzf'
Plug 'junegunn/fzf.vim'
Plug 'prabirshrestha/asyncomplete-file.vim'
Plug 'prabirshrestha/asyncomplete-buffer.vim'  " <--- Add this line
call plug#end()
" Mostrar popup automáticamente
let g:asyncomplete_auto_popup = 1

" Tiempo de respuesta
set updatetime=100

" Activar completado por buffer
autocmd User asyncomplete_setup call asyncomplete#register_source({
    \ 'name': 'buffer',
    \ 'allowlist': ['*'],
    \ 'completor': function('asyncomplete#sources#buffer#completor')
    \ })
set completeopt=menuone,noinsert,noselect
" Aceptar autocompletado con Enter
inoremap <expr> <CR> pumvisible() ? (complete_info().selected == -1 ? "\<C-n>\<C-y>" : "\<C-y>") : "\<CR>"

call asyncomplete#register_source(asyncomplete#sources#buffer#get_source_options({
    \ 'name': 'buffer',
    \ 'allowlist': ['*'],
    \ 'completor': function('asyncomplete#sources#buffer#completor'),
    \ 'config': {
    \    'max_buffer_size': 5000000,
    \  },
    \ }))
" Limita la altura del menú desplegable a 5 líneas
set pumheight=5

sign define JumpSign text=>> texthl=Search



function! JumpLine()

    let l:first = line('w0')
    let l:last  = line('w$')

    let l:labels = split('abcdefghijklmnopqrstuvwxyzVWXYZ', '\zs')

    let l:map = {}

    let l:id = 1
    let l:i = 0

    " limpiar signs anteriores
    execute 'sign unplace * group=jumpgroup'

    " =========================
    " DIBUJAR LETRAS
    " =========================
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

    redraw
    echo "1 letra = saltar | 2 letras = seleccionar rango"

    " =========================
    " PRIMERA TECLA
    " =========================
    let l:key1 = nr2char(getchar())

    if !has_key(l:map, l:key1)
        execute 'sign unplace * group=jumpgroup'
        redraw
        return
    endif

    let l:start_line = l:map[l:key1]

    redraw
    " =========================
    " SOLO SALTO
    " =========================
    execute l:start_line
    execute 'sign unplace * group=jumpgroup'
endfunction



function! RangeJumpOrSelect()

    let l:first = line('w0')
    let l:last  = line('w$')

    let l:labels = split('abcdefghijklmnopqrstuvwxyzVWXYZ', '\zs')

    let l:map = {}

    let l:id = 1
    let l:i = 0

    " limpiar signs anteriores
    execute 'sign unplace * group=jumpgroup'

    " =========================
    " DIBUJAR LETRAS
    " =========================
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

    redraw
    echo "1 letra = saltar | 2 letras = seleccionar rango"

    " =========================
    " PRIMERA TECLA
    " =========================
    let l:key1 = nr2char(getchar())

    if !has_key(l:map, l:key1)
        execute 'sign unplace * group=jumpgroup'
        redraw
        return
    endif

    let l:start_line = l:map[l:key1]

    redraw
    echo "segunda letra para rango (ESC cancela)"

    " =========================
    " ESPERAR SEGUNDA TECLA
    " =========================
    let l:c = getchar()

    " ESC => solo saltar
    if l:c == 27
        execute 'sign unplace * group=jumpgroup'
        execute l:start_line
        redraw
        return
    endif

    let l:key2 = nr2char(l:c)

    " =========================
    " LIMPIAR SIGNS
    " =========================
    execute 'sign unplace * group=jumpgroup'
    redraw

    " =========================
    " SOLO SALTO
    " =========================
    if !has_key(l:map, l:key2)
        execute l:start_line
        return
    endif

    " =========================
    " RANGO VISUAL
    " =========================
    let l:end_line = l:map[l:key2]

    if l:start_line > l:end_line
        let [l:start_line, l:end_line] =
                    \ [l:end_line, l:start_line]
    endif

    " mover al inicio
    call cursor(l:start_line, 1)

    " iniciar visual line
    normal! V

    " extender selección
    call cursor(l:end_line, 1)

endfunction

nnoremap f :call RangeJumpOrSelect()<CR>
vnoremap f <Esc>:call RangeJumpOrSelect()<CR>


function! JumpSearch()

    let l:query = g:input_resultado
    if empty(l:query)
        return
    endif

    let l:labels = split('abcdefghijklmnopqrstuvwxyzMBNOKG', '\zs')

    let l:first = line('w0')
    let l:last  = line('w$')

    let l:matches = {}
    let l:sign_id = 1
    let l:i = 0

    " limpiar
    execute 'sign unplace * group=jumpsearch'
    call clearmatches()

    " recorrer líneas visibles
    for l:num in range(l:first, l:last)

        let l:line = getline(l:num)
        let l:start = 0

        while 1

            let l:pos = match(l:line, l:query, l:start)

            if l:pos == -1
                break
            endif

            if l:i >= len(l:labels)
                break
            endif

            let l:char = l:labels[l:i]

            " guardar posición
            let l:matches[l:char] = [l:num, l:pos + 1]

            " resaltar coincidencia
            call matchaddpos(
                        \ 'Search',
                        \ [[l:num, l:pos + 1, strlen(l:query)]],
                        \ 10
                        \ )

            " crear sign
            execute 'sign define JumpSearchSign' . l:i .
                        \ ' text=' . l:char .
                        \ ' texthl=ErrorMsg'

            execute 'sign place ' . l:sign_id .
                        \ ' line=' . l:num .
                        \ ' name=JumpSearchSign' . l:i .
                        \ ' group=jumpsearch buffer=' . bufnr('%')

            let l:i += 1
            let l:sign_id += 1

            let l:start = l:pos + strlen(l:query)

        endwhile
    endfor

    redraw
    echo "Letra para saltar: "

    let l:key = nr2char(getchar())

    " limpiar
    execute 'sign unplace * group=jumpsearch'
    call clearmatches()
    redraw

    if has_key(l:matches, l:key)

        let [l:line, l:col] = l:matches[l:key]

        call cursor(l:line, l:col)

    endif

endfunction
function! BuscarMode()
    botright 1new
    setlocal buftype=nofile	 
    setlocal bufhidden=wipe	 
    setlocal noswapfile
    inoremap <buffer> <Space> <Esc>:call FinalizarInput()<CR>
    startinsert
endfunction
nnoremap j :call BuscarMode()<CR>
vnoremap j <Esc>:call BuscarMode()<CR>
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

function! CrearInputSingle()
    " 1. Crear la ventana
    botright 1new
    
    " 2. Configuración de comportamiento
    setlocal buftype=nofile
    setlocal bufhidden=wipe
    setlocal noswapfile
    
    " 3. Mapear la tecla Space solo para este búfer
    " Usamos <buffer> para que el espacio siga funcionando normal fuera de aquí
    inoremap <buffer> <Space> <Esc>:call FinalizarInput()<CR>:call JumpLine()<CR>
    
    " 4. Entrar en modo insertar automáticamente
    startinsert
endfunction


function! CrearInputDired()
    " 1. Crear la ventana
    botright 1new
    
    " 2. Configuración de comportamiento
    setlocal buftype=nofile
    setlocal bufhidden=wipe
    setlocal noswapfile
    
    " 3. Mapear la tecla Space solo para este búfer
    " Usamos <buffer> para que el espacio siga funcionando normal fuera de aquí
    inoremap <buffer> <Space> <Esc>:call FinalizarInput()<CR>:call NetrwCreateDir()<CR>
    
    " 4. Entrar en modo insertar automáticamente
    startinsert
endfunction


function! CrearInputFile()
    " 1. Crear la ventana
    botright 1new
    
    " 2. Configuración de comportamiento
    setlocal buftype=nofile
    setlocal bufhidden=wipe
    setlocal noswapfile
    
    " 3. Mapear la tecla Space solo para este búfer
    " Usamos <buffer> para que el espacio siga funcionando normal fuera de aquí
    inoremap <buffer> <Space> <Esc>:call FinalizarInput()<CR>:call NetrwCreateFile()<CR>
    
    " 4. Entrar en modo insertar automáticamente
    startinsert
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

function! WordMove()
    nnoremap <BS> w
    nnoremap <Space> b
endfunction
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
nnoremap c V`a

vnoremap <BS> <Esc><C-d>v
vnoremap <Space> <Esc><C-u>v
nnoremap e :call WordMove()<CR>
nnoremap t :call CrearInputSingle()<CR>
vnoremap t <Esc>:call CrearInputSingle()<CR>
function! NetrwCreateDir()
    let l:name = g:input_resultado

    if empty(l:name)
        return
    endif

    let l:path = b:netrw_curdir . '/' . l:name

    call mkdir(l:path, "p")

    " refrescar netrw
    edit
endfunction
autocmd FileType netrw nnoremap <buffer> w :call CrearInputDired()<CR>

function! NetrwCreateFile()

    let l:name = g:input_resultado
    if empty(l:name)
        return
    endif

    let l:path = b:netrw_curdir . '/' . l:name

    " crear archivo vacío
    call writefile([], l:path)

    " refrescar netrw
    edit
endfunction
autocmd FileType netrw nnoremap <buffer> e :call CrearInputFile()<CR>
autocmd FileType netrw nnoremap <buffer> q :q<CR>
autocmd FileType netrw nnoremap <buffer> o <Down>
autocmd FileType netrw nnoremap <buffer> p k
autocmd FileType netrw nnoremap <buffer> a :echo expand('%:p:h')<CR>
let g:netrw_banner = 0
nnoremap <CR> :
" comandos 
command! CpPath let @+ = expand('%:p') | echo "Ruta copiada al portapapeles: " . @+
command! SelectAll normal! ggVG

