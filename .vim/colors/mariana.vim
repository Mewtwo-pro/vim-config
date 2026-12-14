" Esquema de colores Mariana (inspirado en Sublime Text)
set background=dark
highlight clear

if exists("syntax_on")
  syntax reset
endif

let g:colors_name = "mariana"

" Interfaz y fondo
hi Normal       guifg=#d8dee9 guibg=#303841 ctermfg=253 ctermbg=237
hi CursorLine   guibg=#343d46 cterm=NONE ctermbg=238
hi CursorColumn guibg=#343d46 ctermbg=238
hi ColorColumn  guibg=#343d46 ctermbg=238
hi LineNr       guifg=#65737e guibg=#303841 ctermfg=243 ctermbg=237
hi CursorLineNr guifg=#d8dee9 guibg=#343d46 gui=bold ctermfg=253 ctermbg=238
hi VertSplit    guifg=#4f5b66 guibg=#303841 ctermfg=240 ctermbg=237
hi StatusLine   guifg=#d8dee9 guibg=#343d46 gui=NONE ctermfg=253 ctermbg=238
hi StatusLineNC guifg=#65737e guibg=#303841 gui=NONE ctermfg=243 ctermbg=237
hi Visual       guibg=#4f5b66 ctermbg=240
hi Search       guifg=#303841 guibg=#fac863 ctermfg=237 ctermbg=221
hi IncSearch    guifg=#303841 guibg=#f99157 ctermfg=237 ctermbg=209
hi Pmenu        guifg=#d8dee9 guibg=#343d46 ctermfg=253 ctermbg=238
hi PmenuSel     guifg=#303841 guibg=#6699cc ctermfg=237 ctermbg=68
hi MatchParen   guifg=#ffffff guibg=#4f5b66 gui=bold ctermfg=255 ctermbg=240

" Sintaxis general
hi Comment      guifg=#a7adba gui=italic ctermfg=248
hi Constant     guifg=#f99157 ctermfg=209
hi String       guifg=#99c794 ctermfg=114
hi Character    guifg=#99c794 ctermfg=114
hi Number       guifg=#f99157 ctermfg=209
hi Boolean      guifg=#f99157 ctermfg=209
hi Float        guifg=#f99157 ctermfg=209

hi Identifier   guifg=#ec5f67 ctermfg=203
hi Function     guifg=#6699cc ctermfg=68

hi Statement    guifg=#c594c5 ctermfg=176
hi Conditional  guifg=#c594c5 ctermfg=176
hi Repeat       guifg=#c594c5 ctermfg=176
hi Label        guifg=#c594c5 ctermfg=176
hi Operator     guifg=#5fb3b3 ctermfg=73
hi Keyword      guifg=#c594c5 ctermfg=176
hi Exception    guifg=#ec5f67 ctermfg=203

hi PreProc      guifg=#c594c5 ctermfg=176
hi Include      guifg=#c594c5 ctermfg=176
hi Define       guifg=#c594c5 ctermfg=176
hi Macro        guifg=#ec5f67 ctermfg=203

hi Type         guifg=#fac863 ctermfg=221
hi StorageClass guifg=#c594c5 ctermfg=176
hi Structure    guifg=#fac863 ctermfg=221
hi Typedef      guifg=#fac863 ctermfg=221

hi Special      guifg=#5fb3b3 ctermfg=73
hi Delimiter    guifg=#5fb3b3 ctermfg=73
hi Tag          guifg=#ec5f67 ctermfg=203
hi Underlined   guifg=#6699cc gui=underline ctermfg=68
hi Error        guifg=#ffffff guibg=#ec5f67 ctermfg=255 ctermbg=203
hi Todo         guifg=#303841 guibg=#fac863 gui=bold ctermfg=237 ctermbg=221
" Fold discreto sin llamar la atención
hi Folded       guifg=#4f5b66 guibg=#343d46 gui=NONE ctermfg=240 ctermbg=238 cterm=NONE
" Ajustes específicos para HTML (como en la imagen)
hi htmlTag      guifg=#5fb3b3 ctermfg=73
hi htmlEndTag   guifg=#5fb3b3 ctermfg=73
hi htmlTagName  guifg=#ec5f67 ctermfg=203
hi htmlArg      guifg=#c594c5 ctermfg=176
hi htmlSpecialTagName guifg=#ec5f67 ctermfg=203
hi htmlString   guifg=#99c794 ctermfg=114

" Colores para la terminal integrada (:terminal) estilo Mariana
hi Terminal guifg=#d8dee9 guibg=#303841

if has('terminal')
  let g:terminal_ansi_colors = [
        \ '#303841',
        \ '#ec5f67',
        \ '#99c794',
        \ '#fac863',
        \ '#6699cc',
        \ '#c594c5',
        \ '#5fb3b3',
        \ '#d8dee9',
        \ '#65737e',
        \ '#f99157',
        \ '#99c794',
        \ '#fac863',
        \ '#6699cc',
        \ '#c594c5',
        \ '#5fb3b3',
        \ '#ffffff'
        \ ]
endif
