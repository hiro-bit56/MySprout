require 'rails_helper'

RSpec.describe "HomesNewRecords", type: :system do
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

  let!(:test_date) do
    Date.new(2026, 4, 1)
  end

  def view_test_record
    select "#{test_date.year}", from: "date_year"
    select "#{test_date.month}月", from: "date_month"
    click_button "検索"
  end

  describe "当日の記録" do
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

      it "記録後、選択した評価を表示" do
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

      it "記録と保存の一致" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "very_good"
        )
      end

      it "記録と表示の一致" do
        expect { click_button "最高" }.to change(MoodRecord, :count).by(1)

        within("#day-record") do
          expect(page).to have_text("最高")
        end
      end
    end

    context "良いでの記録" do
      it "記録件数の一致" do
        expect { click_button "良い" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        expect { click_button "良い" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "good"
        )
      end

      it "記録と表示の一致" do
        expect { click_button "良い" }.to change(MoodRecord, :count).by(1)

        within("#day-record") do
          expect(page).to have_text("良い")
        end
      end
    end

    context "普通での記録" do
      it "記録件数の一致" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "usually"
        )
      end

      it "記録と表示の一致" do
        expect { click_button "普通" }.to change(MoodRecord, :count).by(1)

        within("#day-record") do
          expect(page).to have_text("普通")
        end
      end
    end

    context "悪いでの記録" do
      it "記録件数の一致" do
        expect { click_button "悪い" }.to change(MoodRecord, :count).by(1)
      end

      it "記録とDBの一致" do
        expect { click_button "悪い" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "bad"
        )
      end

      it "記録と表示の一致" do
        expect { click_button "悪い" }.to change(MoodRecord, :count).by(1)

        within("#day-record") do
          expect(page).to have_text("悪い")
        end
      end
    end

    context "最悪での記録" do
      it "記録件数の一致" do
        expect { click_button "最悪" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        expect { click_button "最悪" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          record_on: Date.current,
          mood_level: "very_bad"
        )
      end

      it "記録と表示の一致" do
        expect { click_button "最悪" }.to change(MoodRecord, :count).by(1)

        within("#day-record") do
          expect(page).to have_text("最悪")
        end
      end
    end
  end

  describe "直近の記録(新規登録)" do
    context "共通の処理" do
      it "新規記録画面が開ける" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end

        expect(page).to have_current_path(new_mood_record_path(record_on: Date.current.yesterday))
        expect(page).to have_text("記録(新規)")
      end

      it "新規記録画面の日付欄が想定通り" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end

        yesterday = Date.current.yesterday
        expect(page).to have_field "mood_record[record_on]", with: yesterday.strftime('%Y-%m-%d')
      end

      it "ログインユーザーのデータが作成される" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end

        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
        registered_record = MoodRecord.find_by(record_on: Date.current.yesterday)
        expect(registered_record).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id
        )
      end

      it "記録成功メッセージが表示" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end

        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
        expect(page).to have_text('記録に成功しました。')
      end

      it "記録➡ホーム画面に遷移" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end

        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
      end
    end

    context "最高での記録" do
      it "記録件数の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: Date.current.yesterday)
        expect(registered_record).to have_attributes(
          record_on: Date.current.yesterday,
          mood_level: "very_good"
        )
      end

      it "記録と表示の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        within("#week-record-#{Date.current.yesterday.day}日") do
          expect(page).to have_text("#{Date.current.yesterday.day}日")
          expect(page).to have_text("最高")
        end
      end
    end

    context "良いでの記録" do
      it "記録件数の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: Date.current.yesterday)
        expect(registered_record).to have_attributes(
          record_on: Date.current.yesterday,
          mood_level: "good"
        )
      end

      it "記録と表示の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        within("#week-record-#{Date.current.yesterday.day}日") do
          expect(page).to have_text("#{Date.current.yesterday.day}日")
          expect(page).to have_text("良い")
        end
      end
    end

    context "普通での記録" do
      it "記録件数の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: Date.current.yesterday)
        expect(registered_record).to have_attributes(
          record_on: Date.current.yesterday,
          mood_level: "usually"
        )
      end

      it "記録と表示の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        within("#week-record-#{Date.current.yesterday.day}日") do
          expect(page).to have_text("#{Date.current.yesterday.day}日")
          expect(page).to have_text("普通")
        end
      end
    end

    context "悪いでの記録" do
      it "記録件数の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: Date.current.yesterday)
        expect(registered_record).to have_attributes(
          record_on: Date.current.yesterday,
          mood_level: "bad"
        )
      end

      it "記録と表示の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        within("#week-record-#{Date.current.yesterday.day}日") do
          expect(page).to have_text("#{Date.current.yesterday.day}日")
          expect(page).to have_text("悪い")
        end
      end
    end

    context "最悪での記録" do
      it "記録件数の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: Date.current.yesterday)
        expect(registered_record).to have_attributes(
          record_on: Date.current.yesterday,
          mood_level: "very_bad"
        )
      end

      it "記録と表示の一致" do
        within("#week-record-#{Date.current.yesterday.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        within("#week-record-#{Date.current.yesterday.day}日") do
          expect(page).to have_text("#{Date.current.yesterday.day}日")
          expect(page).to have_text("最悪")
        end
      end
    end
  end

  describe "記録検索(新規登録)" do
    context "共通の処理" do
      it "新規記録画面が開ける" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end

        expect(page).to have_current_path(new_mood_record_path(record_on: test_date))
        expect(page).to have_text("記録(新規)")
      end

      it "新規記録画面の日付欄が想定通り" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end

        expect(page).to have_field "mood_record[record_on]", with: test_date.strftime('%Y-%m-%d')
      end

      it "ログインユーザーのデータが作成される" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end

        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
        registered_record = MoodRecord.find_by(record_on: test_date)
        expect(registered_record).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id
        )
      end

      it "記録成功メッセージが表示" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end

        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
        expect(page).to have_text('記録に成功しました。')
      end

      it "記録➡ホーム画面に遷移" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end

        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
      end
    end

    context "最高での記録" do
      it "記録件数の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: test_date)
        expect(registered_record).to have_attributes(
          record_on: test_date,
          mood_level: "very_good"
        )
      end

      it "記録と表示の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        view_test_record
        within("#month-record-#{test_date.day}日") do
          expect(page).to have_text("#{test_date.day}日")
          expect(page).to have_text("最高")
        end
      end
    end

    context "良いでの記録" do
      it "記録件数の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: test_date)
        expect(registered_record).to have_attributes(
          record_on: test_date,
          mood_level: "good"
        )
      end

      it "記録と表示の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        view_test_record
        within("#month-record-#{test_date.day}日") do
          expect(page).to have_text("#{test_date.day}日")
          expect(page).to have_text("良い")
        end
      end
    end

    context "普通での記録" do
      it "記録件数の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: test_date)
        expect(registered_record).to have_attributes(
          record_on: test_date,
          mood_level: "usually"
        )
      end

      it "記録と表示の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        view_test_record
        within("#month-record-#{test_date.day}日") do
          expect(page).to have_text("#{test_date.day}日")
          expect(page).to have_text("普通")
        end
      end
    end

    context "悪いでの記録" do
      it "記録件数の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: test_date)
        expect(registered_record).to have_attributes(
          record_on: test_date,
          mood_level: "bad"
        )
      end

      it "記録と表示の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        view_test_record
        within("#month-record-#{test_date.day}日") do
          expect(page).to have_text("#{test_date.day}日")
          expect(page).to have_text("悪い")
        end
      end
    end

    context "最悪での記録" do
      it "記録件数の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
      end

      it "記録と保存の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        registered_record = MoodRecord.find_by(record_on: test_date)
        expect(registered_record).to have_attributes(
          record_on: test_date,
          mood_level: "very_bad"
        )
      end

      it "記録と表示の一致" do
        view_test_record
        within("#month-record-#{test_date.day}日") do
          click_link "登録"
        end
        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "記録" }.to change(MoodRecord, :count).by(1)

        view_test_record
        within("#month-record-#{test_date.day}日") do
          expect(page).to have_text("#{test_date.day}日")
          expect(page).to have_text("最悪")
        end
      end
    end
  end
end


