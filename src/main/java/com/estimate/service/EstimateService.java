package com.estimate.service;

import com.estimate.model.Estimate;
import com.estimate.model.EstimateItem;

import jakarta.servlet.ServletContext;
import java.time.LocalDate;
import java.util.*;

/**
 * 見積サービスクラス（モックデータ使用）
 * ※ 実運用ではDBアクセスに置き換える
 */
public class EstimateService {

    private static final String SESSION_KEY = "estimateDataStore";

    /**
     * データストアを取得（ServletContextにキャッシュ）
     */
    @SuppressWarnings("unchecked")
    private Map<String, Estimate> getDataStore(ServletContext ctx) {
        Map<String, Estimate> store =
            (Map<String, Estimate>) ctx.getAttribute(SESSION_KEY);
        if (store == null) {
            store = new LinkedHashMap<>();
            initMockData(store);
            ctx.setAttribute(SESSION_KEY, store);
        }
        return store;
    }

    /**
     * モックデータ初期化
     */
    private void initMockData(Map<String, Estimate> store) {
        // サンプル見積 1
        Estimate e1 = new Estimate("EST001", "EST-2024-001", "株式会社サンプル商事");
        e1.setCustomerAddress("東京都千代田区大手町1-1-1");
        e1.setEstimateDate(LocalDate.of(2024, 10, 1));
        e1.setExpiryDate(LocalDate.of(2024, 10, 31));
        e1.setTitle("Webシステム開発一式");
        e1.setRemarks("ご不明な点はお気軽にお問い合わせください。");
        e1.setStatus("sent");
        e1.getItems().add(new EstimateItem(1, "要件定義・設計", "システム要件定義書作成", 1, "式", 300000));
        e1.getItems().add(new EstimateItem(2, "システム開発", "フロントエンド・バックエンド開発", 3, "ヶ月", 600000));
        e1.getItems().add(new EstimateItem(3, "テスト", "単体・結合テスト実施", 1, "式", 150000));
        e1.getItems().add(new EstimateItem(4, "運用サポート", "リリース後1ヶ月サポート", 1, "式", 50000));
        store.put(e1.getId(), e1);

        // サンプル見積 2
        Estimate e2 = new Estimate("EST002", "EST-2024-002", "有限会社テスト工業");
        e2.setCustomerAddress("大阪府大阪市北区梅田2-2-2");
        e2.setEstimateDate(LocalDate.of(2024, 10, 10));
        e2.setExpiryDate(LocalDate.of(2024, 11, 10));
        e2.setTitle("サーバー保守・運用サービス");
        e2.setRemarks("月額料金には監視・バックアップが含まれます。");
        e2.setStatus("approved");
        e2.getItems().add(new EstimateItem(1, "サーバー監視", "24時間365日監視サービス", 12, "ヶ月", 30000));
        e2.getItems().add(new EstimateItem(2, "バックアップ", "日次バックアップ・7世代保管", 12, "ヶ月", 10000));
        e2.getItems().add(new EstimateItem(3, "セキュリティパッチ適用", "月1回定期メンテナンス", 12, "回", 20000));
        store.put(e2.getId(), e2);

        // サンプル見積 3
        Estimate e3 = new Estimate("EST003", "EST-2024-003", "個人事業主 田中太郎");
        e3.setCustomerAddress("神奈川県横浜市中区山下町3-3-3");
        e3.setEstimateDate(LocalDate.of(2024, 10, 15));
        e3.setExpiryDate(LocalDate.of(2024, 11, 15));
        e3.setTitle("ホームページ制作");
        e3.setRemarks("初回修正3回まで無償対応いたします。");
        e3.setStatus("draft");
        e3.getItems().add(new EstimateItem(1, "デザイン制作", "トップページ・下層ページデザイン", 1, "式", 80000));
        e3.getItems().add(new EstimateItem(2, "コーディング", "レスポンシブ対応HTML/CSS", 1, "式", 60000));
        e3.getItems().add(new EstimateItem(3, "CMS組込み", "WordPress導入・設定", 1, "式", 30000));
        store.put(e3.getId(), e3);
    }

    /** 全件取得 */
    public List<Estimate> findAll(ServletContext ctx) {
        return new ArrayList<>(getDataStore(ctx).values());
    }

    /** ID検索 */
    public Estimate findById(ServletContext ctx, String id) {
        return getDataStore(ctx).get(id);
    }

    /** 保存（新規・更新共通） */
    public void save(ServletContext ctx, Estimate estimate) {
        if (estimate.getId() == null || estimate.getId().isEmpty()) {
            // 新規
            String newId = generateId(ctx);
            estimate.setId(newId);
        }
        getDataStore(ctx).put(estimate.getId(), estimate);
    }

    /** 削除 */
    public boolean delete(ServletContext ctx, String id) {
        return getDataStore(ctx).remove(id) != null;
    }

    /** ID採番 */
    private String generateId(ServletContext ctx) {
        int size = getDataStore(ctx).size();
        return String.format("EST%03d", size + 1);
    }

    /** 見積番号自動生成 */
    public String generateEstimateNo(ServletContext ctx) {
        LocalDate today = LocalDate.now();
        int size = getDataStore(ctx).size() + 1;
        return String.format("EST-%d%02d-%03d",
            today.getYear(), today.getMonthValue(), size);
    }
}
