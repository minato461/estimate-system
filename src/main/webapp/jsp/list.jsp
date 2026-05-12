<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>見積一覧 - 見積システム</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<!-- ===== Navbar ===== -->
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container-fluid px-4">
        <a class="navbar-brand d-flex align-items-center" href="${pageContext.request.contextPath}/estimates">
            <span class="brand-icon"><i class="bi bi-file-earmark-text text-dark"></i></span>
            EstimateSystem
        </a>
        <div class="ms-auto">
            <a href="${pageContext.request.contextPath}/estimates/new"
               class="btn btn-warning btn-sm fw-bold">
                <i class="bi bi-plus-circle me-1"></i>新規見積作成
            </a>
        </div>
    </div>
</nav>

<!-- ===== フラッシュメッセージ ===== -->
<c:if test="${not empty flashMessage}">
    <div class="alert alert-success flash-alert d-flex align-items-center" role="alert" id="flashAlert">
        <i class="bi bi-check-circle-fill me-2"></i>
        <span>${flashMessage}</span>
        <button type="button" class="btn-close ms-auto" onclick="$('#flashAlert').fadeOut()"></button>
    </div>
</c:if>

<!-- ===== メインコンテンツ ===== -->
<div class="page-header">
    <div class="container-fluid px-4">
        <div class="d-flex justify-content-between align-items-center">
            <h1><i class="bi bi-list-ul me-2 text-primary"></i>見積一覧</h1>
            <span class="text-muted small">${estimates.size()} 件</span>
        </div>
    </div>
</div>

<div class="container-fluid px-4">

    <!-- ===== フィルタ ===== -->
    <div class="card mb-3">
        <div class="card-body py-2">
            <form method="get" action="${pageContext.request.contextPath}/estimates" class="d-flex align-items-center gap-2">
                <span class="text-muted small me-1"><i class="bi bi-funnel me-1"></i>ステータス絞り込み:</span>
                <c:forEach var="s" items="${['', 'draft', 'sent', 'approved']}">
                    <c:set var="labels" value="${{'' : '全て', 'draft' : '下書き', 'sent' : '送付済', 'approved' : '承認済'}}" />
                    <button type="submit" name="status" value="${s}"
                            class="btn btn-sm ${filterStatus == s || (filterStatus == null && s == '') ? 'btn-primary' : 'btn-outline-secondary'}">
                        ${labels[s]}
                    </button>
                </c:forEach>
            </form>
        </div>
    </div>

    <!-- ===== テーブル ===== -->
    <div class="card">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover mb-0">
                    <thead>
                        <tr>
                            <th>見積番号</th>
                            <th>顧客名</th>
                            <th>件名</th>
                            <th>見積日</th>
                            <th>有効期限</th>
                            <th class="text-end">合計金額（税込）</th>
                            <th class="text-center">ステータス</th>
                            <th class="text-center">操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty estimates}">
                                <tr>
                                    <td colspan="8" class="text-center py-5 text-muted">
                                        <i class="bi bi-inbox fs-3 d-block mb-2"></i>
                                        見積データがありません
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="est" items="${estimates}">
                                    <tr>
                                        <td class="text-mono fw-bold text-primary">${est.estimateNo}</td>
                                        <td>
                                            <i class="bi bi-building me-1 text-muted"></i>
                                            ${est.customerName}
                                        </td>
                                        <td>${est.title}</td>
                                        <td>
                                            <c:if test="${est.estimateDate != null}">
                                                <fmt:formatDate value="${est.estimateDate}" pattern="yyyy/MM/dd" type="date"/>
                                                <%-- LocalDate の場合は JSTL fmt:formatDate が直接使えないため JSP scriptlet で対応 --%>
                                                ${est.estimateDate}
                                            </c:if>
                                        </td>
                                        <td>${est.expiryDate}</td>
                                        <td class="amount-cell">
                                            ¥<fmt:formatNumber value="${est.totalAmount}" type="number"/>
                                        </td>
                                        <td class="text-center">
                                            <span class="badge ${est.statusBadgeClass}">
                                                ${est.statusLabel}
                                            </span>
                                        </td>
                                        <td class="text-center">
                                            <a href="${pageContext.request.contextPath}/estimates/edit?id=${est.id}"
                                               class="action-link text-primary me-1">
                                                <i class="bi bi-pencil-square me-1"></i>編集
                                            </a>
                                            <a href="#" class="action-link text-danger"
                                               onclick="confirmDelete('${est.id}', '${est.estimateNo}')">
                                                <i class="bi bi-trash me-1"></i>削除
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

</div><!-- /container -->

<!-- ===== 削除確認モーダル ===== -->
<div class="modal fade" id="deleteModal" tabindex="-1">
    <div class="modal-dialog modal-sm">
        <div class="modal-content">
            <div class="modal-header border-0 pb-0">
                <h5 class="modal-title text-danger"><i class="bi bi-exclamation-triangle me-2"></i>削除確認</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <p class="mb-1">以下の見積を削除しますか？</p>
                <p class="fw-bold" id="deleteTargetNo"></p>
                <p class="text-danger small">この操作は取り消せません。</p>
            </div>
            <div class="modal-footer border-0 pt-0">
                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">キャンセル</button>
                <form id="deleteForm" method="post" action="${pageContext.request.contextPath}/estimates/delete">
                    <input type="hidden" name="id" id="deleteTargetId">
                    <button type="submit" class="btn btn-danger btn-sm">削除する</button>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- ===== Scripts ===== -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
    // 削除確認モーダル表示
    function confirmDelete(id, estimateNo) {
        $('#deleteTargetId').val(id);
        $('#deleteTargetNo').text(estimateNo);
        new bootstrap.Modal('#deleteModal').show();
    }

    // フラッシュメッセージ自動非表示
    setTimeout(() => {
        $('#flashAlert').fadeOut(600);
    }, 4000);
</script>
</body>
</html>
