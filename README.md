# 見積システム (Estimate System)

## 技術スタック
- JavaEE (Servlet + JSP)
- Bootstrap 5
- jQuery 3.x
- jsPDF (PDF出力)

## プロジェクト構造
```
estimate-system/
├── src/main/
│   ├── java/com/estimate/
│   │   ├── model/
│   │   │   ├── Estimate.java
│   │   │   └── EstimateItem.java
│   │   ├── servlet/
│   │   │   ├── EstimateListServlet.java
│   │   │   ├── EstimateCreateServlet.java
│   │   │   ├── EstimateEditServlet.java
│   │   │   └── EstimateDeleteServlet.java
│   │   └── service/
│   │       └── EstimateService.java
│   └── webapp/
│       ├── WEB-INF/
│       │   └── web.xml
│       ├── jsp/
│       │   ├── list.jsp
│       │   ├── create.jsp
│       │   └── edit.jsp
│       └── css/
│           └── style.css
└── pom.xml
```

## セットアップ
1. Maven プロジェクトとして開く
2. Tomcat 10.x にデプロイ
3. http://localhost:8080/estimate-system/ にアクセス
