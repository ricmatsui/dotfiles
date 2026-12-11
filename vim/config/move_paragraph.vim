" [p ]p - Move paragraph up/down past the neighboring paragraph
" Overrides built-in [p ]p (put with indent) and unimpaired's linewise put
function! s:ParagraphBounds(lnum) abort
  let [first, last] = [a:lnum, a:lnum]
  while first > 1 && getline(first - 1) !=# ''
    let first -= 1
  endwhile
  while last < line('$') && getline(last + 1) !=# ''
    let last += 1
  endwhile
  return [first, last]
endfunction

" Swap paragraph a (above) with paragraph b, keeping the blank lines between
function! s:SwapParagraphs(a, b) abort
  let [a_len, b_len] = [a:a[1] - a:a[0] + 1, a:b[1] - a:b[0] + 1]
  let gap = a:b[0] - a:a[1] - 1
  execute 'keepjumps' a:b[0] . ',' . a:b[1] . 'move' (a:a[0] - 1)
  let gap_start = a:a[0] + b_len + a_len
  execute 'keepjumps' gap_start . ',' . (gap_start + gap - 1) . 'move' (a:a[0] + b_len - 1)
endfunction

function! s:MoveParagraph(direction, count) abort
  for _ in range(a:count)
    let lnum = line('.')
    if getline(lnum) ==# ''
      return
    endif
    let current = s:ParagraphBounds(lnum)
    let offset = lnum - current[0]
    if a:direction ==# 'up'
      let neighbor = prevnonblank(current[0] - 1)
      if neighbor == 0
        break
      endif
      let above = s:ParagraphBounds(neighbor)
      call s:SwapParagraphs(above, current)
      call cursor(above[0] + offset, col('.'))
    else
      let neighbor = nextnonblank(current[1] + 1)
      if neighbor == 0
        break
      endif
      let below = s:ParagraphBounds(neighbor)
      call s:SwapParagraphs(current, below)
      let new_first = current[0] + (below[1] - below[0] + 1) + (below[0] - current[1] - 1)
      call cursor(new_first + offset, col('.'))
    endif
  endfor
  silent! call repeat#set("\<Plug>(move-paragraph-" . a:direction . ')', a:count)
endfunction

nnoremap <silent> <Plug>(move-paragraph-up) :<C-u>call <SID>MoveParagraph('up', v:count1)<CR>
nnoremap <silent> <Plug>(move-paragraph-down) :<C-u>call <SID>MoveParagraph('down', v:count1)<CR>
nmap [p <Plug>(move-paragraph-up)
nmap ]p <Plug>(move-paragraph-down)
