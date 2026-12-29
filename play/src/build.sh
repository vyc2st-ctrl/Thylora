#!/bin/sh
# Needs: npm i esbuild d3-geo topojson-client us-atlas world-atlas. Run from play/src with NODE_PATH at that node_modules.
set -e
for x in game:guess-where-im-going live:live-from-edereairah marks:how-we-say-it jar:the-jar store:the-store call:a-call-from-our-world; do n=${x%%:*}; o=${x#*:}
 "$NODE_PATH/.bin/esbuild" $n/$n.js --bundle --minify --format=iife --loader:.json=json --legal-comments=none --outfile=/tmp/$n.out.js --log-level=error
 python3 -c "
import sys
n,o=sys.argv[1:];a=open('/tmp/'+n+'.out.js').read().replace('</script','<\\\\/script');open('../'+o+'.html','w').write(open(n+'/'+n+'.html').read().replace('/*APP*/',a))" $n $o; done
