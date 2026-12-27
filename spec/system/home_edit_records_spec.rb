require 'rails_helper'

RSpec.describe "HomeEditRecords", type: :system do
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

  def week_test_record_create(mood_lenel: "very_good")
    within("#week-record-#{week_test_date.day}日") do
      click_link "登録"
    end
    choose "mood_record_mood_level_#{mood_lenel}", allow_label_click: true
    expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
  end

  def week_test_date
    Date.current.yesterday
  end

  def month_test_record_create(mood_lenel: "very_good")
    month_view_test_date(month_test_date)
    within("#month-record-#{month_test_date.day}日") do
      click_link "登録"
    end
    choose "mood_record_mood_level_#{mood_lenel}", allow_label_click: true
    expect { click_button "記録" }.to change(MoodRecord, :count).by(1)
  end

  def month_test_date
    Date.new(2026, 4, 1)
  end

  def month_view_test_date(date)
    select "#{date.year}", from: "date_year"
    select "#{date.month}月", from: "date_month"
    click_button "検索"
  end

  describe "直近の記録(編集)" do
    context "共通の処理" do
      it "編集画面が開ける" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        id = MoodRecord.find_by(record_on: week_test_date).id
        expect(page).to have_current_path(edit_mood_record_path(id))
        expect(page).to have_text("記録(編集)")
      end

      it "新規記録画面の日付欄が想定通り" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        expect(page).to have_field "mood_record[record_on]", with: week_test_date.strftime('%Y-%m-%d')
      end

      it "編集後のDB確認(ユーザーid&日付が変わらない)" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: week_test_date)
        expect(registered_record).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id,
          record_on: week_test_date,
          mood_level: "good"
        )
      end

      it "編集成功メッセージが表示" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        expect(page).to have_text('編集に成功しました。')
      end

      it "編集➡ホーム画面に遷移" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
      end
    end

    context "各評価での確認" do
      it "最高：編集後、DBの評価が「最高」になる" do
        week_test_record_create(mood_lenel: "good")
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: week_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "very_good"
        )
      end

      it "良い：編集後、DBの評価が「良い」になる" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: week_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "good"
        )
      end

      it "普通：編集後、DBの評価が「普通」になる" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: week_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "usually"
        )
      end

      it "悪い：編集後、DBの評価が「悪い」になる" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: week_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "bad"
        )
      end

      it "最悪：編集後、DBの評価が「最悪」になる" do
        week_test_record_create
        within("#week-record-#{week_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: week_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "very_bad"
        )
      end
    end
  end

  describe "記録検索(編集)" do
    context "共通の処理" do
      it "編集画面が開ける" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        id = MoodRecord.find_by(record_on: month_test_date).id
        expect(page).to have_current_path(edit_mood_record_path(id))
        expect(page).to have_text("記録(編集)")
      end

      it "新規記録画面の日付欄が想定通り" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        expect(page).to have_field "mood_record[record_on]", with: month_test_date.strftime('%Y-%m-%d')
      end

      it "編集後のDB確認(ユーザーid&日付が変わらない)" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: month_test_date)
        expect(registered_record).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id,
          record_on: month_test_date,
          mood_level: "good"
        )
      end

      it "編集成功メッセージが表示" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        expect(page).to have_text('編集に成功しました。')
      end

      it "編集➡ホーム画面に遷移" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
      end
    end

    context "各評価での確認" do
      it "最高：編集後、DBの評価が「最高」になる" do
        month_test_record_create(mood_lenel: "good")
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: month_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "very_good"
        )
      end

      it "良い：編集後、DBの評価が「良い」になる" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: month_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "good"
        )
      end

      it "普通：編集後、DBの評価が「普通」になる" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: month_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "usually"
        )
      end

      it "悪い：編集後、DBの評価が「悪い」になる" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: month_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "bad"
        )
      end

      it "最悪：編集後、DBの評価が「最悪」になる" do
        month_test_record_create
        month_view_test_date(month_test_date)
        within("#month-record-#{month_test_date.day}日") do
          click_link "編集"
        end

        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "上書き" }.to change(MoodRecord, :count).by(0)
        registered_record = MoodRecord.find_by(record_on: month_test_date)
        expect(registered_record).to have_attributes(
          mood_level: "very_bad"
        )
      end
    end
  end

  
end
