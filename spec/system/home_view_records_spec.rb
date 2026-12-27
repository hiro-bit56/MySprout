require 'rails_helper'

RSpec.describe "HomeViewRecords", type: :system do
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

  let!(:record2025_01_01) do
    MoodRecord.create(
      user_id:  User.find_by(email: "test@example.com").id,
      record_on:  date_2025_01_01,
      mood_level: "very_good"
    )
  end

  let!(:record2026_01_01) do
    MoodRecord.create(
      user_id:  User.find_by(email: "test@example.com").id,
      record_on:  date_2026_01_01,
      mood_level: "good"
    )
  end

  let!(:record2026_01_31) do
    MoodRecord.create(
      user_id:  User.find_by(email: "test@example.com").id,
      record_on:  date_2026_01_31,
      mood_level: "usually"
    )
  end

  let!(:record2026_02_01) do
    MoodRecord.create(
      user_id:  User.find_by(email: "test@example.com").id,
      record_on:  date_2026_02_01,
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
      record_on:  date_2026_04_01,
      mood_level: "very_bad"
    )
  end

  def date_2025_01_01
    Date.new(2025, 1, 1)
  end

  def date_2026_01_01
    Date.new(2026, 1, 1)
  end

  def date_2026_01_31
    Date.new(2026, 1, 31)
  end

  def date_2026_02_01
    Date.new(2026, 2, 1)
  end

  def date_2026_04_01
    Date.new(2026, 4, 1)
  end

  def month_view_test_date(date)
    select "#{date.year}", from: "date_year"
    select "#{date.month}月", from: "date_month"
    click_button "検索"
  end

  describe "記録検索" do
    context "検索機能" do
      it "2025年1月を指定すると、その月の記録が表示される" do
        month_view_test_date(date_2025_01_01)

        expect(page).to have_select("date_year", selected: "#{date_2025_01_01.year}")
        expect(page).to have_select("date_month", selected: "#{date_2025_01_01.month}月")
        within("#view-month-record") do
          expect(page).to have_text("01日", count: 1)
        end
        within("#month-record-#{date_2025_01_01.day}日") do
          expect(page).to have_text("最高")
        end
      end

      it "2026年1月を指定すると、その月の記録が表示される" do
        month_view_test_date(date_2026_01_01)

        expect(page).to have_select("date_year", selected: "#{date_2026_01_01.year}")
        expect(page).to have_select("date_month", selected: "#{date_2026_01_01.month}月")
        within("#view-month-record") do
          expect(page).to have_text("01日", count: 1)
        end
        within("#month-record-#{date_2026_01_01.day}日") do
          expect(page).to have_text("良い")
        end
      end

      it "指定した年月以外の記録が表示されない" do
        month_view_test_date(date_2026_01_01)

        within("#view-month-record") do
          expect(page).to have_text("01日", count: 1)
          expect(page).to have_text("31日", count: 1)
          expect(page).to have_text("良い")
          expect(page).to have_text("普通")
          expect(page).not_to have_text("悪い")
        end
      end

      it "記録が存在しない月でも正常に画面が表示される" do
        month_view_test_date(date_2026_04_01)

        expect(page).to have_select("date_year", selected: "#{date_2026_04_01.year}")
        expect(page).to have_select("date_month", selected: "#{date_2026_04_01.month}月")
        within("#view-month-record") do
          date_2026_04_01.all_month.each do |date|
            expect(page).to have_text("#{date.strftime("%d")}日", count: 1)
          end
        end
      end
    end

    context "記録の表示" do
      it "他ユーザーの記録が表示されない" do
        month_view_test_date(date_2026_04_01)

        within("#month-record-#{date_2026_04_01.day}日") do
          expect(page).not_to have_text("最悪")
        end
      end
    end
  end

end

