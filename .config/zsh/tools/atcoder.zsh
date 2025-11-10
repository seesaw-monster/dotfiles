# AtCoder関連のコマンド

# テストケースの実行
function test-case () { oj t -c "python3 $@" -d ./tests/}
# 提出
function teisyutu () { acc s "$@" -- --guess-python-interpreter pypy -w 0 -y}
