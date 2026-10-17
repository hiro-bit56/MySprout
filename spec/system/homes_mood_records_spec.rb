require 'rails_helper'

RSpec.describe "HomesMoodRecords", type: :system do
  before do
    driven_by(:rack_test)

    visit "/login"

    fill_in "メールアドレス", with: test_user.email
    fill_in "パスワード", with: "pass12"
    click_button "ログイン"
  end

  let(:test_user) do
    User.create!(
      name: "テスト",
      email: "test@example.com",
      password: "pass12",
      password_confirmation: "pass12"
    )
  end

  let!(:record2025) do
    MoodRecord.create(
      user_id:  User.find_by(email: "test@example.com").id,
      record_on:  Date.new(2025, 1, 1),
      mood_level: "very_good"
    )
  end

  let!(:record2026_01_01) do
    MoodRecord.create(
      user_id:  User.find_by(email: "test@example.com").id,
      record_on:  Date.new(2026, 1, 1),
      mood_level: "good"
    )
  end

  let!(:record2026_01_31) do
    MoodRecord.create(
      user_id:  User.find_by(email: "test@example.com").id,
      record_on:  Date.new(2026, 1, 31),
      mood_level: "usually"
    )
  end

  let!(:record2026_02_01) do
    MoodRecord.create(
      user_id:  User.find_by(email: "test@example.com").id,
      record_on:  Date.new(2026, 2, 1),
      mood_level: "bad"
    )
  end

  let!(:other_user) do
    User.create(
      name: "ダミー",
      email: "dummy@example.com",
      password: "pass12",
      password_confirmation: "pass12"
    )
  end

  let!(:other_record) do
    MoodRecord.create(
      user_id:  User.find_by(email: "dummy@example.com").id,
      record_on:  Date.new(2026, 4, 1),
      mood_level: "very_bad"
    )
  end

  describe "気分の記録(ホーム画面)" do
    context "共通の処理" do
      it "ホーム画面が表示可能" do
        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
      end

      it "ログインユーザーのデータとして保存される" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)
        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id
        )
      end

      it "記録後、入力用アイコンが消える" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)
        expect(page).not_to have_button('最高')
      end

      it "記録成功メッセージが表示" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)
        expect(page).to have_text('記録に成功しました。')
      end

      it "記録後、ホーム画面が表示" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)
        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
      end
    end

    context "最高での記録" do
      it "記録件数の一致" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)
      end

      it "記録データと保存データの一致(気分と日付)" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "very_good"
        )
      end

      it "記録データと表示データの一致(気分と日付)" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        expect(page).to have_text("最高")
        expect(page).to have_text("#{Date.current.day}日")
      end
    end

    context "良いでの記録" do
      it "記録件数の一致" do
        expect { click_button "良い" }.to change(MoodRecord, :count).by(1)
      end

      it "記録データと保存データの一致(気分と日付)" do
        expect { click_button "良い" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "good"
        )
      end

      it "記録データと表示データの一致(気分と日付)" do
        expect { click_button "良い" }.to change(MoodRecord, :count).by(1)

        expect(page).to have_text("良い")
        expect(page).to have_text("#{Date.current.day}日")
      end
    end

    context "普通での記録" do
      it "記録件数の一致" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)
      end

      it "記録データと保存データの一致(気分と日付)" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "usually"
        )
      end

      it "記録データと表示データの一致(気分と日付)" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)

        expect(page).to have_text("普通")
        expect(page).to have_text("#{Date.current.day}日")
      end
    end

    context "悪いでの記録" do
      it "記録件数の一致" do
        expect { click_button "悪い" }.to change(MoodRecord, :count).by(1)
      end

      it "記録データと保存データの一致(気分と日付)" do
        expect { click_button "悪い" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "bad"
        )
      end

      it "記録データと表示データの一致(気分と日付)" do
        expect { click_button "悪い" }.to change(MoodRecord, :count).by(1)

        expect(page).to have_text("悪い")
        expect(page).to have_text("#{Date.current.day}日")
      end
    end

    context "最悪での記録" do
      it "記録件数の一致" do
        expect { click_button "最悪" }.to change(MoodRecord, :count).by(1)
      end

      it "記録データと保存データの一致(気分と日付)" do
        expect { click_button "最悪" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "very_bad"
        )
      end

      it "記録データと表示データの一致(気分と日付)" do
        expect { click_button "最悪" }.to change(MoodRecord, :count).by(1)

        expect(page).to have_text("最悪")
        expect(page).to have_text("#{Date.current.day}日")
      end
    end
  end

  describe "気分の閲覧(ホーム画面)" do
    context "検索機能" do
      it "2025年1月を指定すると、その月の記録が表示される" do
        select "2025", from: "date_year"
        select "1月", from: "date_month"
        click_button "検索"

        expect(page).to have_text("2025年1月の記録")
        expect(page).to have_text("01日", count: 1)
        expect(page).to have_text("最高")
      end

      it "2026年1月を指定すると、その月の記録が表示される" do
        select "2026", from: "date_year"
        select "1月", from: "date_month"
        click_button "検索"

        expect(page).to have_text("2026年1月の記録")
        expect(page).to have_text("01日", count: 1)
        expect(page).to have_text("良い")
      end

      it "指定した年月以外の記録が表示されない" do
        select "2026", from: "date_year"
        select "1月", from: "date_month"
        click_button "検索"

        expect(page).to have_text("2026年1月の記録")
        expect(page).to have_text("01日", count: 1)
        expect(page).to have_text("良い")
        expect(page).to have_text("31日", count: 1)
        expect(page).to have_text("普通")
        expect(page).not_to have_text("悪い")
      end

      it "記録が存在しない月でも正常に画面が表示される" do
        select "2026", from: "date_year"
        select "3月", from: "date_month"
        click_button "検索"

        expect(page).to have_text("2026年3月の記録")
      end
    end

    context "記録の表示" do
      it "他ユーザーの記録が表示されない" do
        select "2026", from: "date_year"
        select "4月", from: "date_month"
        click_button "検索"

        expect(page).to have_text("2026年4月の記録")
        expect(page).not_to have_text("01日", count: 1)
        expect(page).not_to have_text("最悪")
      end
    end
  end

  describe "記録編集" do
    context "共通の処理" do
      it "編集画面に遷移できる" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        click_link "編集"
        id = MoodRecord.find_by(record_on: Date.current).id
        expect(page).to have_current_path(edit_mood_record_path(id))
        expect(page).to have_text("記録の編集")
      end

      it "日付の入力欄確認(選択した日付＆値の変更不可)" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        click_link "編集"
        expect(page).to have_field('mood_record_record_on', with: Date.current, readonly: true)
      end

      it "編集後のDB確認(日付が変わらない＆記録件数が変わらない)" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)
        expect(MoodRecord.exists?(record_on: Date.current)).to be true

        click_link "編集"
        choose '普通'
        expect { click_button "上書き" }.not_to change(MoodRecord, :count)
        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "usually"
        )
      end

      it "編集成功時の処理が正常(ホーム画面遷移＆メッセージ)" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        click_link "編集"
        choose '普通'
        click_button "上書き"

        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
        expect(page).to have_text("上書きに成功しました。")
      end
    end

    context "各評価での確認" do
      it "最高：編集後、DBの評価が「最高」になる" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)

        click_link "編集"
        choose "最高"
        expect { click_button "上書き" }.not_to change(MoodRecord, :count)
        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          mood_level: "very_good"
        )
      end

      it "良い：編集後、DBの評価が「良い」になる" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)

        click_link "編集"
        choose "良い"
        expect { click_button "上書き" }.not_to change(MoodRecord, :count)
        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          mood_level: "good"
        )
      end

      it "普通：編集後、DBの評価が「普通」になる" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        click_link "編集"
        choose "普通"
        expect { click_button "上書き" }.not_to change(MoodRecord, :count)
        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          mood_level: "usually"
        )
      end

      it "悪い：編集後、DBの評価が「悪い」になる" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)

        click_link "編集"
        choose "悪い"
        expect { click_button "上書き" }.not_to change(MoodRecord, :count)
        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          mood_level: "bad"
        )
      end

      it "最悪：編集後、DBの評価が「最悪」になる" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)

        click_link "編集"
        choose "最悪"
        expect { click_button "上書き" }.not_to change(MoodRecord, :count)
        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          mood_level: "very_bad"
        )
      end
    end

    context "記録の削除" do
      it "削除成功時、成功メッセージが表示＆ホーム画面に遷移" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        expect { click_link "削除" }.to change(MoodRecord, :count).by(-1)
        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
        expect(page).to have_text("削除に成功しました。")
      end

      it "指定の記録が削除される(表示の削除とDBの記録削除を確認)" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        expect { click_link "削除" }.to change(MoodRecord, :count).by(-1)
        expect(page).not_to have_text("#{Date.current.day}日")
        expect(MoodRecord.exists?(record_on: Date.current)).to be_falsey
      end

      it "指定以外の記録は削除されない" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        expect { click_link "削除" }.to change(MoodRecord, :count).by(-1)
      end
    end
  end

  
end
