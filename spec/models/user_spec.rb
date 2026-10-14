require 'rails_helper'

RSpec.describe User, type: :model do
  let(:user) do
    User.new(
      name: "テスト",
      email: "test@example.com",
      password: "pass12",
      password_confirmation: "pass12"
    )
  end

  describe "バリデーションのテスト" do
    context "バリデーション有効の確認" do
      it "全て既入力で有効" do
        expect(user).to be_valid
      end
    end

    context "ニックネーム" do
      it "未入力で無効" do
        user.name = nil
        expect(user).not_to be_valid
      end
    end

    context "メールアドレス" do
      it "未入力で無効" do
        user.email = nil
        expect(user).not_to be_valid
      end

      it "重複の場合は無効" do
        user.save!
        
        user2 = User.new(
          name: "テスト2",
          email: user.email,
          password: "pass12",
          password_confirmation: "pass12"
        )
        
        expect(user2).not_to be_valid
      end
    end

    context "パスワード" do
      it "未入力で無効" do
        user.password = nil
        expect(user).not_to be_valid
      end

      it "文字数不足" do
        user.password = "test"
        expect(user).not_to be_valid
      end
    end

    context "パスワード確認" do
      it "未入力で無効" do
        user.password_confirmation = nil
        expect(user).not_to be_valid
      end

      it "パスワードとの不一致" do
        user.password_confirmation = "test56"
        expect(user).not_to be_valid
      end
    end
  end
end
