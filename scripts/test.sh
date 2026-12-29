#!/bin/zsh
# Unit tests, then whole sessions in a hidden window: each script in tests/e2e plays on its own copy
# of tests/sample, with a stand-in for the AI. Everything runs side by side. Usage: scripts/test.sh
cd "${0:A:h}/.."
root=$PWD
[ -x .toolchain/blood ] && export PATH=$PWD/.toolchain:$PATH
tmp=$(mktemp -d)
blood test > $tmp/unit.log 2>&1 &
unit=$!
blood build --dev -o build/vein-test || { wait $unit; echo "logs in $tmp"; exit 1; }
typeset -A jobs_of
for s in tests/e2e/*.vein; do
  name=${s:t:r}
  mkdir -p $tmp/$name/home
  cp -R tests/sample $tmp/$name/orbit
  (cd $tmp/$name/orbit && git init -q -b main && git add -A && git -c user.name=t -c user.email=t@example.com commit -qm Start)
  sed "s|@OUT|$tmp|g" $s > $tmp/$name/script
  ( cd $tmp/$name && VEIN_CLAUDE=$root/tests/stub/claude VEIN_CURL=$root/tests/stub/curl ANTHROPIC_API_KEY=test-key VEIN_HOME=$PWD/home perl -e 'alarm 60; exec @ARGV' $root/build/vein-test $PWD/orbit --script $PWD/script > $tmp/$name.log 2>&1 ) &
  pid=$!
  jobs_of[$name]=$pid
done
bad=0
wait $unit || bad=1
tail -1 $tmp/unit.log; [ $bad = 0 ] || grep -v "^ok" $tmp/unit.log | head -60
for name pid in ${(kv)jobs_of}; do
  if wait $pid; then echo "ok   $name ($(grep -c '^ok' $tmp/$name.log) checks)"; else echo "FAIL $name"; grep -v '^ok' $tmp/$name.log; bad=1; fi
done
[ $bad = 0 ] && rm -rf $tmp || echo "logs in $tmp"
exit $bad
