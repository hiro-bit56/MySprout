require 'rails_helper'

RSpec.describe "Users", type: :system do
  before do
    driven_by(:rack_test)

    visit "/users/new"
  end

  def input_user(name: "テスト", email: "test@example.com")
    fill_in "ニックネーム", with: name
    fill_in "メールアドレス", with: email
    fill_in "パスワード(6文字以上)", with: "pass12"
    fill_in "パスワード確認(6文字以上)", with: "pass12"
  end

  describe "ユーザー登録" do
    context "正常系" do
      it "URLに対して正しい画面が表示される" do
        expect(page).to have_current_path("/users/new")
        expect(page).to have_text("ユーザー登録")
      end

      it "ユーザー登録成功(メッセージで判断)" do
        input_user
        click_button "登録する"
        expect(page).to have_text("ユーザー登録が完了しました")
      end

      it "登録成功時、ログインページへの遷移" do
        input_user
        click_button "登録する"
        expect(page).to have_current_path("/login")
        expect(page).to have_text("ログイン")
      end

      it "登録成功時、情報をDBへ保存" do
        input_user
        
        expect { click_button "登録する" }.to change(User, :count).by(1)
        registered_user = User.find_by(email: "test@example.com")
        expect(registered_user).to have_attributes(
          name: "テスト",
          email: "test@example.com"
        )
      end
    end

    context "異常系" do
      it "ユーザー登録失敗(メッセージで判断)" do
        input_user(email: "")
        click_button "登録する"
        expect(page).to have_text("ユーザー登録に失敗しました")
      end

      it "登録失敗時、ユーザー登録ページにとどまる" do
        input_user(email: "")
        click_button "登録する"
        expect(page).to have_current_path("/users") # 再描画なのでURLはusersになる
        expect(page).to have_text("ユーザー登録")
      end

      it "登録失敗時、DBに情報が未保存" do
        input_user(email: "")
        expect { click_button "登録する" }.not_to change(User, :count)
      end
    end
  end
end
