package com.estimate.model;

/**
 * 見積明細モデルクラス
 */
public class EstimateItem {

    private int lineNo;        // 行番号
    private String itemName;   // 品目名
    private String detail;     // 詳細・仕様
    private int quantity;      // 数量
    private String unit;       // 単位
    private long unitPrice;    // 単価

    public EstimateItem() {}

    public EstimateItem(int lineNo, String itemName, String detail,
                        int quantity, String unit, long unitPrice) {
        this.lineNo = lineNo;
        this.itemName = itemName;
        this.detail = detail;
        this.quantity = quantity;
        this.unit = unit;
        this.unitPrice = unitPrice;
    }

    // 金額 = 数量 × 単価
    public long getAmount() {
        return (long) quantity * unitPrice;
    }

    // Getters and Setters
    public int getLineNo() { return lineNo; }
    public void setLineNo(int lineNo) { this.lineNo = lineNo; }

    public String getItemName() { return itemName; }
    public void setItemName(String itemName) { this.itemName = itemName; }

    public String getDetail() { return detail; }
    public void setDetail(String detail) { this.detail = detail; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }

    public long getUnitPrice() { return unitPrice; }
    public void setUnitPrice(long unitPrice) { this.unitPrice = unitPrice; }
}
