require 'rails_helper'

RSpec.describe "Supports", type: :system do
  before do
    driven_by(:rack_test)

    visit "/login"

    fill_in "メールアドレス", with: test_user.email
    fill_in "パスワード", with: "pass12"
    click_button "ログイン"

    visit "/support/list"
  end

  let(:test_user) do
    User.create!(
      name: "テスト",
      email: "test@example.com",
      password: "pass12",
      password_confirmation: "pass12"
    )
  end

  def logout
    click_link "ログアウト"
    visit "/support/list"
  end

  describe "ヘルプ画面(ログアウト状態)" do
    context "リスト画面" do
      it "画面が正常に表示される" do
        logout

        expect(page).to have_text("各種資料")
      end

      it "アドレスが正常" do
        logout

        expect(page).to have_current_path("/support/list")
      end
    end

    context "使い方" do
      it "画面が正常に表示される" do
        logout

        click_link "使い方"
        expect(page).to have_text("使い方")
        expect(page).to have_text("気分の記録")
      end

      it "アドレスが正常" do
        logout

        click_link "使い方"
        expect(page).to have_current_path("/support/howto")
      end
    end

    context "利用規約" do
      it "画面が正常に表示される" do
        logout

        click_link "利用規約"
        expect(page).to have_text("利用規約")
        expect(page).to have_text("第1条(本規約への同意)")
      end

      it "アドレスが正常" do
        logout

        click_link "利用規約"
        expect(page).to have_current_path("/support/terms")
      end
    end

    context "プライバシーポリシー" do
      it "画面が正常に表示される" do
        logout

        click_link "プライバシーポリシー"
        expect(page).to have_text("プライバシーポリシー")
        expect(page).to have_text("第1条(取得する情報)")
      end

      it "アドレスが正常" do
        logout

        click_link "プライバシーポリシー"
        expect(page).to have_current_path("/support/policy")
      end
    end

    context "アンケート" do
      it "ログイン画面に遷移される" do
        logout

        click_link "アンケート"
        expect(page).to have_text("ログイン")
        expect(page).to have_text("ログインをお願いします")
        expect(page).to have_current_path("/login")
      end
    end
  end

  describe "ヘルプ画面(ログイン状態)" do
    context "リスト画面" do
      it "画面が正常に表示される" do
        expect(page).to have_text("各種資料")
      end

      it "アドレスが正常" do
        expect(page).to have_current_path("/support/list")
      end
    end

    context "使い方" do
      it "画面が正常に表示される" do
        click_link "使い方"
        expect(page).to have_text("使い方")
        expect(page).to have_text("気分の記録")
      end

      it "アドレスが正常" do
        click_link "使い方"
        expect(page).to have_current_path("/support/howto")
      end
    end

    context "利用規約" do
      it "画面が正常に表示される" do
        click_link "利用規約"
        expect(page).to have_text("利用規約")
        expect(page).to have_text("第1条(本規約への同意)")
      end

      it "アドレスが正常" do
        click_link "利用規約"
        expect(page).to have_current_path("/support/terms")
      end
    end

    context "プライバシーポリシー" do
      it "画面が正常に表示される" do
        click_link "プライバシーポリシー"
        expect(page).to have_text("プライバシーポリシー")
        expect(page).to have_text("第1条(取得する情報)")
      end

      it "アドレスが正常" do
        click_link "プライバシーポリシー"
        expect(page).to have_current_path("/support/policy")
      end
    end

    context "アンケート" do
      it "画面が正常に表示される" do
        click_link "アンケート"
        expect(page).to have_text("アンケート")
        expect(page).to have_text("質問")
      end

      it "アドレスが正常" do
        click_link "アンケート"
        expect(page).to have_current_path("/support/feed_backs/new")
      end

      it "Q1の回答がない場合は、ページ遷移しない(DBも更新されない)" do
        click_link "アンケート"
        expect { click_button "送信する" }.not_to change(FeedBack, :count)

        expect(page).to have_current_path("/support/feed_backs")
        expect(page).to have_text("アンケート")
        expect(page).to have_text("質問")
        expect(page).to have_text("アンケートの送信に失敗しました。")
      end

      it "回答後にホーム画面に遷移" do
        click_link "アンケート"
        choose "feed_back_q1_agree"
        expect { click_button "送信する" }.to change(FeedBack, :count).by(1)

        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
        expect(page).to have_text("回答ありがとうございます。")
      end

      it "Q1のみで回答(そう思う)" do
        click_link "アンケート"
        choose "feed_back_q1_agree"
        expect { click_button "送信する" }.to change(FeedBack, :count).by(1)

        registered_feedback = FeedBack.last
        expect(registered_feedback).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id,
          q1: "agree"
        )
      end

      it "Q1のみで回答(どちらともいえない)" do
        click_link "アンケート"
        choose "feed_back_q1_maybe"
        expect { click_button "送信する" }.to change(FeedBack, :count).by(1)

        registered_feedback = FeedBack.last
        expect(registered_feedback).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id,
          q1: "maybe"
        )
      end

      it "Q1のみで回答(思わない)" do
        click_link "アンケート"
        choose "feed_back_q1_disagree"
        expect { click_button "送信する" }.to change(FeedBack, :count).by(1)

        registered_feedback = FeedBack.last
        expect(registered_feedback).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id,
          q1: "disagree"
        )
      end

      it "Q1～Q3全てに回答して回答可能" do
        click_link "アンケート"
        choose "feed_back_q1_agree"
        fill_in "feed_back_q2", with: "テストQ2"
        fill_in "feed_back_q3", with: "テストQ3"
        expect { click_button "送信する" }.to change(FeedBack, :count).by(1)

        expect(page).to have_current_path("/homes")
        expect(page).to have_text("今日の気分")
        expect(page).to have_text("回答ありがとうございます。")
      end

      it "Q1～Q3の回答が正しく保存される" do
        click_link "アンケート"
        choose "feed_back_q1_agree"
        fill_in "feed_back_q2", with: "テストQ2"
        fill_in "feed_back_q3", with: "テストQ3"
        expect { click_button "送信する" }.to change(FeedBack, :count).by(1)

        registered_feedback = FeedBack.last
        expect(registered_feedback).to have_attributes(
          user_id: User.find_by(email: "test@example.com").id,
          q1: "agree",
          q2: "テストQ2",
          q3: "テストQ3"
        )
      end
    end
  end
end
