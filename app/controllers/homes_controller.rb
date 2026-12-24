class HomesController < ApplicationController
  def index
    # 当日の記録機能
    @mood_record = MoodRecord.new
    mood_list
    @today_mood = current_user.mood_records.find_by(record_on: Date.current)

    # 評価の目安機能
    @rating_guidelines = current_user.rating_guidelines

    # 直近の記録表示機能
    # 検索範囲の設定
    @year = year_params
    @month = month_params
    date_range_week = (Date.current - 6.days)..Date.current
  
    # データの取得
    mood_records_week = current_user.mood_records.where(record_on: date_range_week).index_by(&:record_on)
    # 表示用データ作成
    @record_week = date_range_week.map do |date|
      mood_records_week[date] || MoodRecord.new(record_on: date)
    end

    # 記録の閲覧機能
    if year_params.present? && month_params.present?
      # 検索範囲の設定
      @year = year_params
      @month = month_params
      target_date = Date.new(@year, @month, 1)
      date_range_month = target_date.beginning_of_month..target_date.end_of_month

      # 記録があるデータの取得
      mood_records_month = current_user.mood_records.where(record_on: date_range_month).index_by(&:record_on)

      # 表示用データ作成
      @record_month = date_range_month.map do |date|
        mood_records_month[date] || MoodRecord.new(record_on: date)
      end
    else
      @record_month = nil
    end
  end

  private

  def year_params
    # 空のパラメータを許可するためにpermitのみを使用
    tmp = params.permit(date: [ :year ]).dig(:date, :year)
    # データが空の場合はnilが欲しいため三項演算子使用(.to_iはnilだと0を返す)
    tmp.present? ? tmp.to_i : nil
  end

  def month_params
    tmp = params.permit(date: [ :month ]).dig(:date, :month)
    tmp.present? ? tmp.to_i : nil
  end
end
