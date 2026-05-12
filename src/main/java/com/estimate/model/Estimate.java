package com.estimate.model;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * 見積モデルクラス
 */
public class Estimate {

    private String id;
    private String estimateNo;       // 見積番号
    private String customerName;     // 顧客名
    private String customerAddress;  // 顧客住所
    private LocalDate estimateDate;  // 見積日
    private LocalDate expiryDate;    // 有効期限
    private String title;            // 件名
    private String remarks;          // 備考
    private List<EstimateItem> items; // 明細行
    private String status;           // ステータス (draft/sent/approved)

    public Estimate() {
        this.items = new ArrayList<>();
        this.status = "draft";
    }

    public Estimate(String id, String estimateNo, String customerName) {
        this();
        this.id = id;
        this.estimateNo = estimateNo;
        this.customerName = customerName;
    }

    // 合計金額（税抜）
    public long getSubtotal() {
        return items.stream()
                .mapToLong(EstimateItem::getAmount)
                .sum();
    }

    // 消費税額（10%）
    public long getTax() {
        return (long)(getSubtotal() * 0.10);
    }

    // 合計金額（税込）
    public long getTotalAmount() {
        return getSubtotal() + getTax();
    }

    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getEstimateNo() { return estimateNo; }
    public void setEstimateNo(String estimateNo) { this.estimateNo = estimateNo; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerAddress() { return customerAddress; }
    public void setCustomerAddress(String customerAddress) { this.customerAddress = customerAddress; }

    public LocalDate getEstimateDate() { return estimateDate; }
    public void setEstimateDate(LocalDate estimateDate) { this.estimateDate = estimateDate; }

    public LocalDate getExpiryDate() { return expiryDate; }
    public void setExpiryDate(LocalDate expiryDate) { this.expiryDate = expiryDate; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getRemarks() { return remarks; }
    public void setRemarks(String remarks) { this.remarks = remarks; }

    public List<EstimateItem> getItems() { return items; }
    public void setItems(List<EstimateItem> items) { this.items = items; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getStatusLabel() {
        switch (status) {
            case "draft":    return "下書き";
            case "sent":     return "送付済";
            case "approved": return "承認済";
            default:         return "不明";
        }
    }

    public String getStatusBadgeClass() {
        switch (status) {
            case "draft":    return "bg-secondary";
            case "sent":     return "bg-primary";
            case "approved": return "bg-success";
            default:         return "bg-dark";
        }
    }
}
