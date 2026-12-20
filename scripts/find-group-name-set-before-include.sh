#!/bin/sh

EXCL='group|level3|level5|kpdl|meta|altwin|hyper|keypad|inet|srvr_ctrl|shift|nbsp|compose|capslock|eurosign|rupeesign'

find ./symbols -type f -exec awk -v C=2 -v EXCL="$EXCL" '
BEGIN {
  RE_SKIP     = "^[ \t\r]*(//.*)?$"                                  # blank / comment
  RE_EXCLUDED = "^[ \t]*include[ \t]*\"(" EXCL ")"                   # excluded include
  RE_INCLUDE  = "^[ \t]*include[ \t]*\"[^\"]*\""                     # any include
  RE_NAME     = "^[ \t]*name[ \t]*\\[[^]]*\\][ \t]*=[ \t]*\"[^\"]*\"[ \t]*;"  # name[...] = "...";
}

function finish(  i, j, a, b) {
  for (i = 1; i <= nm; i++) {
    if (printed++) print "--"
    a = ms[i] - C; if (a < 1) a = 1
    b = me[i] + C; if (b > total) b = total
    for (j = a; j <= b; j++)
      print pf (j == ms[i] ? ":" : "-") j (j == ms[i] ? ":" : "-") lines[j]
  }
  nm = 0; pn = 0; split("", ms); split("", me); split("", lines)
}

FNR == 1 { if (pf != "") finish(); pf = FILENAME }
{ lines[FNR] = $0; total = FNR; l = tolower($0) }

l ~ RE_SKIP     { next }                                             # transparent
l ~ RE_EXCLUDED { pn = 0; next }                                     # no match
l ~ RE_INCLUDE  { if (pn) { nm++; ms[nm] = pn; me[nm] = FNR } pn = 0; next }
l ~ RE_NAME     { pn = FNR; next }                                   # pending name[]
                { pn = 0 }                                           # anything else breaks the chain

END { if (pf != "") finish() }
' {} +
