module Space
  module Print::Desk
    extend ActiveSupport::Concern

    def to_esc(pr, aim: 'order')
      case aim
      when 'order'
        pr.text_big "#{organ.name}", align: 'center'
        pr.text '预结单', align: 'center'
        pr.dash
        pr.text_big "#{self.class.human_attribute_name(:name)}：#{name}"
        pr.dash

        pr.text '已下单（已支付）：'
        pr.dash
        paid = 0
        paids = []
        orders.where(state: 'init', payment_status: 'all_paid').each do |order|
          paid += order.amount
          order.items.each do |item|
            paids << [item.good_name, item.single_price.to_money.to_s, item.number.to_human, item.amount.to_money.to_s]
          end
        end
        pr.table(headers: { '品名' => 14, '单价' => 7, '数量' => 5, '小计' => 7 }, cols: paids)
        pr.dash
        pr.text "合计（已支付）：#{paid.to_money.to_s}"
        pr.dash

        pr.text '已下单（未支付）：'
        pr.dash
        total = 0
        cols = []
        orders.where(state: 'init', payment_status: 'unpaid').each do |order|
          total += order.amount
          order.items.each do |item|
            cols << [item.good_name, item.single_price.to_money.to_s, item.number.to_human, item.amount.to_money.to_s]
          end
        end
        pr.table(headers: { '品名' => 14, '单价' => 7, '数量' => 5, '小计' => 7 }, cols: cols)
        pr.break_line
        pr.dash
        pr.text "合计（未支付）：#{total.to_money.to_s}"
        pr.break_line
        pr.dash
        organ.print_note.to_s.split("\n").each do |note|
          pr.text note
        end
        pr.text "#{Time.current.to_fs(:wechat)}"
      when 'dinner'
        pr.qrcode_v(product_url, y: 0)
        pr.text_vcenter('扫码点餐')
        pr.text_v_big(name)
      when 'checklist'
        pr.text_big "#{organ.name}", align: 'center'
        pr.text '桌台划菜单', align: 'center'
        pr.dash
        total = 0
        cols = []
        orders.where(state: 'init').each do |order|
          total += order.amount
          order.items.each do |item|
            cols << [item.good_name, item.number.to_human]
          end
        end
        pr.table_big(headers: { '品名' => 24, '数量' => 12 }, cols: cols)
        pr.dash
        pr.text "打印时间：#{Time.current.to_fs(:wechat)}"
      end
    end

  end
end
