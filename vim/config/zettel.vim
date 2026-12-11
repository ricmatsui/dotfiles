let g:zettel_fzf_command = "rg --sortr path --column --line-number --ignore-case --no-heading --color=always "
let g:zettel_fzf_options = ['--exact', '--no-sort', '--bind=ctrl-s:toggle-sort']
" Each wiki's zettel template is template.tpl at its root
let g:zettel_options = map(copy(g:vimwiki_list),
            \ {_, wiki -> {'template': wiki.path . '/template.tpl', 'disable_front_matter': 1}})
nmap <leader>zo :ZettelOpen<CR>
