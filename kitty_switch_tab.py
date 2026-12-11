# Fuzzy switch tabs by their titles as rendered in the tab bar (tab_title_template)
# Runs inside kitty (no_ui), so titles come from kitty's own renderer without remote control round trips

import re
import shlex
import shutil

from kittens.tui.handler import result_handler
from kitty.boss import Boss
from kitty.constants import kitten_exe
from kitty.rgb import color_as_sgr, color_from_int
from kitty.tab_bar import apply_title_template

# fzf only understands ;-separated SGR parameters, kitty's renderer emits 38:2:r:g:b
SGR = re.compile(r'\x1b\[([0-9:;]*)m')


def main(args: list[str]) -> None:
    pass


@result_handler(no_ui=True)
def handle_result(args: list[str], answer: None, target_window_id: int, boss: Boss) -> None:
    active_tm = boss.active_tab_manager
    if active_tm is None:
        return
    tab_managers = [active_tm] + [tm for tm in boss.all_tab_managers if tm is not active_tm]

    entries = []
    start = 1
    previous_tab_id = active_tm.active_tab_history[-1] if active_tm.active_tab_history else None
    for tm in tab_managers:
        for index, tab in enumerate(tm.tabs_to_be_shown_in_tab_bar, 1):
            draw_data, tab_data = tm.tab_bar.draw_data, tab.data_for_tab_bar(tab is tm.active_tab)
            title = apply_title_template(draw_data, tab_data, index)
            # fmt.fg.tab is the tab bar foreground, which is hard to read on the overlay, so use the default foreground
            title = title.replace(f'\x1b[38{color_as_sgr(color_from_int(draw_data.tab_fg(tab_data)))}m', '\x1b[39m')
            title = SGR.sub(lambda m: f'\x1b[{m.group(1).replace(":", ";")}m', title)
            title = re.sub(r'[\t\n\r]', ' ', title)
            entries.append(f'{tab.id}\t{title}')
            if tab.id == previous_tab_id:
                start = len(entries)

    fzf = shutil.which('fzf') or '/opt/homebrew/bin/fzf'
    fzf_args = [
        fzf, '--ansi', '--delimiter=\t', '--with-nth=2..', '--layout=reverse', '--cycle',
        '--info=hidden', '--border=none', '--list-border=rounded', f'--bind=start:pos({start})',
    ]
    script = (
        f'id=$(printf "%s\\n" "$KITTY_TAB_ENTRIES" | {shlex.join(fzf_args)} | cut -f1)'
        f' && [ -n "$id" ] && exec {shlex.quote(kitten_exe())} @ focus-tab --match "id:$id"'
    )
    # The overlay copies the title and cwd of the window it covers, so the tab bar doesn't change while picking
    window = boss.active_window
    if window is None:
        return
    boss.call_remote_control(window, (
        'launch', '--type=overlay', '--allow-remote-control',
        f'--window-title={window.title}', f'--cwd={window.get_cwd_of_child(oldest=True) or "current"}',
        '--env', f'KITTY_TAB_ENTRIES={chr(10).join(entries)}',
        'sh', '-c', script,
    ))
