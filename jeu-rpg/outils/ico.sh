cd /root/w; for i in 0 1 2; do python3 icons.py -- $i/3 2>&1 | grep -E 'ECHEC|Error' & done; wait; python3 sheet.py /root/shots/ic.png 12 110 $(ls game/ui/items/*.png)
