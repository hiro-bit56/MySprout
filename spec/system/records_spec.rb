require 'rails_helper'

RSpec.describe "Records", type: :system do
  before do
    driven_by(:rack_test)

    visit "/login"

    fill_in "メールアドレス", with: test_user.email
    fill_in "パスワード", with: "pass12"
    click_button "ログイン"

    visit "/mood_records/new"
  end

  let(:test_user) do
    User.create!(
      name: "テスト",
      email: "test@example.com",
      password: "pass12",
      password_confirmation: "pass12"
    )
  end

  describe "気分の記録(記録画面)" do
    context "正常系(共通)" do
      it "記録画面が正常に表示される" do
        expect(page).to have_current_path("/mood_records/new")
        expect(page).to have_text("記録")
      end

      it "ログインユーザーの記録として保存される" do
        fill_in "mood_record_record_on", with: Date.current
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.current)
        expect(registered_mood_record).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id
        )
      end

      it "記録後、ホーム画面に遷移する" do
        fill_in "mood_record_record_on", with: Date.current
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
      end

      it "記録成功メッセージが表示される" do
        fill_in "mood_record_record_on", with: Date.current
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        expect(page).to have_current_path("/homes")
        expect(page).to have_text("記録に成功しました。")
      end
    end

    context "日付の検証" do
      it "当日の日付で記録できる(選択とDBの保存が一致)" do
        fill_in "mood_record_record_on", with: Date.current
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        expect(MoodRecord.exists?(record_on: Date.current)).to be true
      end

      it "過去の日付を指定して記録できる(選択とDBの保存が一致)" do
        fill_in "mood_record_record_on", with: Date.new(2026, 1, 1)
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        expect(MoodRecord.exists?(record_on: Date.new(2026, 1, 1))).to be true
      end
    end

    context "気分の検証" do
      it "最高：記録データと保存データの一致" do
        fill_in "mood_record_record_on", with: Date.new(2026, 1, 1)
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.new(2026, 1, 1))
        expect(registered_mood_record).to have_attributes(
          mood_level: "very_good"
        )
      end

      it "良い：記録データと保存データの一致" do
        fill_in "mood_record_record_on", with: Date.new(2026, 1, 1)
        choose "mood_record_mood_level_good", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.new(2026, 1, 1))
        expect(registered_mood_record).to have_attributes(
          mood_level: "good"
        )
      end

      it "普通：記録データと保存データの一致" do
        fill_in "mood_record_record_on", with: Date.new(2026, 1, 1)
        choose "mood_record_mood_level_usually", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.new(2026, 1, 1))
        expect(registered_mood_record).to have_attributes(
          mood_level: "usually"
        )
      end

      it "悪い：記録データと保存データの一致" do
        fill_in "mood_record_record_on", with: Date.new(2026, 1, 1)
        choose "mood_record_mood_level_bad", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.new(2026, 1, 1))
        expect(registered_mood_record).to have_attributes(
          mood_level: "bad"
        )
      end

      it "最悪：記録データと保存データの一致" do
        fill_in "mood_record_record_on", with: Date.new(2026, 1, 1)
        choose "mood_record_mood_level_very_bad", allow_label_click: true
        expect { click_button "記録する" }.to change(MoodRecord, :count).by(1)

        registered_mood_record = MoodRecord.find_by(record_on: Date.new(2026, 1, 1))
        expect(registered_mood_record).to have_attributes(
          mood_level: "very_bad"
        )
      end
    end

    context "異常系(共通)" do
      it "日付未入力で、失敗(DBに保存されない)" do
        choose "mood_record_mood_level_very_good", allow_label_click: true
        expect { click_button "記録する" }.not_to change(MoodRecord, :count)
      end

      it "気分未入力で、失敗(DBに保存されない)" do
        fill_in "mood_record_record_on", with: Date.new(2026, 1, 1)
        expect { click_button "記録する" }.not_to change(MoodRecord, :count)
      end

      it "記録画面に留まる" do
        expect { click_button "記録する" }.not_to change(MoodRecord, :count)

        expect(page).to have_current_path("/mood_records")
        expect(page).to have_text("記録")
      end

      it "失敗メッセージが表示" do
        expect { click_button "記録する" }.not_to change(MoodRecord, :count)

        expect(page).to have_current_path("/mood_records")
        expect(page).to have_text("記録に失敗しました。")
      end
    end

  end

  
end
