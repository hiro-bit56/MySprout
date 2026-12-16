## テストスペックがない画面について
- グラフ画面
  手動確認の方が早く、グラフの形状を確認できるためRspecは非実装
- アプリ連携
  JSONデータを送る必要があるのでリクエストスペックでテスト
  実際のアプリ連携は、手動でテスト
  やるとしたら、上記だが


## システムスペックの実行
- 下記のコードで実行する
  ・全てのRspec
    docker compose exec -e RAILS_ENV=test web bundle exec rspec
  ・特定のファイル
    docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/system/〇〇
- 理由
  development環境でコンテナが実行されているためである。
  test環境で実行することを明示しないと、development環境でRspecが実行される。
  それによって、Host Authorizationでホストへのアクセスが許可されずエラーページが出る