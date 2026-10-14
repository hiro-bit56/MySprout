require 'rails_helper'

RSpec.describe "UserSessions", type: :system do
  before do
    driven_by(:rack_test)

    visit "/users/new"

    fill_in "ニックネーム", with: "テスト"
    fill_in "メールアドレス", with: "test@example.com"
    fill_in "パスワード(6文字以上)", with: "pass12"
    fill_in "パスワード確認(6文字以上)", with: "pass12"
    click_button "登録する"

    visit "/login"
  end

  def login_user(email: "test@example.com", password: "pass12")
    fill_in "メールアドレス", with: email
    fill_in "パスワード", with: password
  end

  describe "ログイン" do
    context "正常系" do
      it "URLに対して正しい画面が表示される" do
        expect(page).to have_current_path("/login")
        expect(page).to have_text("ログイン")
      end

      it "登録済みのアカウントでログイン" do
        login_user
        click_button "ログイン"
        expect(page).to have_text("ログインしました")
      end

      it "ログイン成功後、ホーム画面へ遷移" do
        login_user
        click_button "ログイン"
        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
      end

      it "意図したアカウントでログインしている" do
        login_user
        click_button "ログイン"
        expect(page).to have_text("テスト")
      end
    end

    context "異常系" do
      it "登録済みのアカウントでログイン(パスワード不一致)" do
        login_user(password: "test56")
        click_button "ログイン"
        expect(page).to have_text("ログインに失敗しました")

        visit "/homes"
        expect(page).to have_current_path("/login")
      end

      it "未登録のアカウントでログイン" do
        login_user(email: "error@example.com")
        click_button "ログイン"
        expect(page).to have_text("ログインに失敗しました")

        visit "/homes"
        expect(page).to have_current_path("/login")
      end

      it "ログイン画面に留まる(エラーメッセージも確認)" do
        click_button "ログイン"
        expect(page).to have_text("ログインに失敗しました")
        expect(page).to have_current_path("/login")
      end
    end
  end

  describe "ログアウト" do
    context "正常系" do
      it "ログイン状態でのログアウト(メッセージで確認)" do
        login_user
        click_button "ログイン"

        click_link "ログアウト"
        expect(page).to have_text("ログアウトしました")
      end

      it "ログアウト後、ログインページへの遷移" do
        login_user
        click_button "ログイン"

        click_link "ログアウト"
        expect(page).to have_current_path("/login")
        expect(page).to have_text("ログイン")
      end

      it "ログアウト後は認証が必要なページにアクセスできない" do
        login_user
        click_button "ログイン"

        click_link "ログアウト"
        visit "/homes"
        expect(page).to have_current_path("/login")
        expect(page).to have_text("ログインをお願いします")
      end
    end
  end

end
