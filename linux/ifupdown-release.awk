# Comment out every ifupdown stanza except loopback, so NetworkManager can manage those interfaces.
/^[ \t]*(#|$)/ { print; next }
$1 == "iface" { off = ($2 != "lo") }
$1 == "auto" || $1 ~ /^allow-/ { off = 0; for (i = 2; i <= NF; i++) if ($i != "lo") off = 1 }
$1 ~ /^(source|source-directory|mapping|no-auto-down|no-scripts|rename)$/ { off = ($1 == "mapping") }
{ print (off ? "# nm: " : "") $0 }
