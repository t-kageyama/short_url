# short_url.pl

[English](README.md)

Bitly API v4 を使い、コマンドラインから HTTP または HTTPS の URL を短縮します。

## 準備

JSON::PP が利用できる Perl 5 環境で、cpanminus を使って [cpanfile](cpanfile) の依存ライブラリをインストールします。
以下を実行後、コピーした `token.json` のダミー値を Bitly のアクセストークンに置き換えてください。

```sh
cpanm --installdeps .
cp token.json.example token.json
chmod 600 token.json
```

トークンファイルは公開しないでください。既定で Git の管理対象から除外されるトークンファイルは、プロジェクト直下の `token.json` です。

## 使い方

```sh
./short_url.pl -t token.json -u 'https://example.org/?a=1&b=2' -v
./short_url.pl -h
./short_url.pl --help
./short_url.pl -?
```

`-t` で JSON ファイル、`-u` で短縮対象の URL を指定します。シェルが記号を解釈しないよう、URL は引用符で囲んでください。
`-v` を付けると、進捗を標準エラー出力に表示します。

`-?`、`-h`、`--help` のいずれかを指定すると、トークンを読み込んだり Bitly に接続したりせずにヘルプを表示します。
`-?` はシェルによってワイルドカードとして展開される場合があります。その場合は `-h` または `--help` を使ってください。

成功時は短縮 URL と末尾の改行のみを標準出力に書き込み、終了コード 0 で終了します。
失敗時は原因を標準エラー出力に表示し、標準出力は空のまま、非ゼロの終了コードを返します。

`prove t` で HTTP 通信を模擬したオフラインテストを実行できます。
