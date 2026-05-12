<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${mode == 'edit' ? '見積編集' : '見積作成'} - 見積システム</title>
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
        <div class="ms-auto d-flex gap-2">
            <a href="${pageContext.request.contextPath}/estimates" class="btn btn-outline-light btn-sm">
                <i class="bi bi-arrow-left me-1"></i>一覧へ戻る
            </a>
        </div>
    </div>
</nav>

<!-- ===== Page Header ===== -->
<div class="page-header">
    <div class="container-fluid px-4">
        <div class="d-flex justify-content-between align-items-center">
            <h1>
                <i class="bi bi-file-earmark-plus me-2 text-primary"></i>
                ${mode == 'edit' ? '見積編集' : '見積新規作成'}
            </h1>
            <div class="d-flex gap-2">
                <c:if test="${mode == 'edit'}">
                    <button class="btn btn-outline-primary btn-sm" onclick="showPdfPreview()">
                        <i class="bi bi-file-pdf me-1"></i>PDF出力
                    </button>
                </c:if>
            </div>
        </div>
    </div>
</div>

<!-- ===== バリデーションエラー ===== -->
<c:if test="${not empty errors}">
<div class="container-fluid px-4 mb-3">
    <div class="alert alert-danger d-flex align-items-start">
        <i class="bi bi-exclamation-circle-fill me-2 mt-1 flex-shrink-0"></i>
        <ul class="mb-0 ps-3">
            <c:forEach var="err" items="${errors}">
                <li>${err}</li>
            </c:forEach>
        </ul>
    </div>
</div>
</c:if>

<!-- ===== メインフォーム ===== -->
<div class="container-fluid px-4 pb-5">
    <c:set var="formAction" value="${mode == 'edit'
        ? pageContext.request.contextPath.concat('/estimates/edit')
        : pageContext.request.contextPath.concat('/estimates/new')}" />

    <form method="post" action="${formAction}" id="estimateForm" novalidate>
        <c:if test="${mode == 'edit'}">
            <input type="hidden" name="id" value="${estimate.id}">
        </c:if>

        <!-- ===== 基本情報 ===== -->
        <div class="card mb-4">
            <div class="card-header">
                <i class="bi bi-info-circle me-2 text-primary"></i>基本情報
            </div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label fw-semibold">見積番号 <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="estimateNo"
                               value="${estimate.estimateNo}" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label fw-semibold">見積日 <span class="text-danger">*</span></label>
                        <input type="date" class="form-control" name="estimateDate"
                               value="${estimate.estimateDate}" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label fw-semibold">有効期限</label>
                        <input type="date" class="form-control" name="expiryDate"
                               value="${estimate.expiryDate}">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label fw-semibold">顧客名 <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="customerName"
                               value="${estimate.customerName}" placeholder="例：株式会社〇〇" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label fw-semibold">顧客住所</label>
                        <input type="text" class="form-control" name="customerAddress"
                               value="${estimate.customerAddress}" placeholder="例：東京都千代田区...">
                    </div>
                    <div class="col-md-8">
                        <label class="form-label fw-semibold">件名 <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="title"
                               value="${estimate.title}" placeholder="例：Webシステム開発一式" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label fw-semibold">ステータス</label>
                        <select class="form-select" name="status">
                            <option value="draft"    ${estimate.status == 'draft'    ? 'selected' : ''}>下書き</option>
                            <option value="sent"     ${estimate.status == 'sent'     ? 'selected' : ''}>送付済</option>
                            <option value="approved" ${estimate.status == 'approved' ? 'selected' : ''}>承認済</option>
                        </select>
                    </div>
                    <div class="col-12">
                        <label class="form-label fw-semibold">備考</label>
                        <textarea class="form-control" name="remarks" rows="2"
                                  placeholder="備考・注意事項など">${estimate.remarks}</textarea>
                    </div>
                </div>
            </div>
        </div>

        <!-- ===== 明細行 ===== -->
        <div class="card mb-4">
            <div class="card-header d-flex justify-content-between align-items-center">
                <span><i class="bi bi-table me-2 text-primary"></i>明細</span>
                <button type="button" class="btn btn-outline-primary btn-sm" id="addRowBtn">
                    <i class="bi bi-plus me-1"></i>行を追加
                </button>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-bordered mb-0" id="item-table">
                        <thead>
                            <tr>
                                <th style="width:3%"  class="text-center">#</th>
                                <th style="width:25%">品目名 <span class="text-danger">*</span></th>
                                <th style="width:25%">詳細・仕様</th>
                                <th style="width:8%"  class="text-center">数量</th>
                                <th style="width:8%"  class="text-center">単位</th>
                                <th style="width:13%" class="text-end">単価（円）</th>
                                <th style="width:13%" class="text-end">金額（円）</th>
                                <th style="width:5%"  class="text-center">削除</th>
                            </tr>
                        </thead>
                        <tbody id="item-tbody">
                            <c:choose>
                                <c:when test="${not empty estimate.items}">
                                    <c:forEach var="item" items="${estimate.items}" varStatus="s">
                                    <tr class="item-row">
                                        <td class="text-center row-no text-muted small">${s.index + 1}</td>
                                        <td>
                                            <input type="text" class="form-control" name="itemName[]"
                                                   value="${item.itemName}" placeholder="品目名" required>
                                        </td>
                                        <td>
                                            <input type="text" class="form-control" name="detail[]"
                                                   value="${item.detail}" placeholder="詳細（任意）">
                                        </td>
                                        <td>
                                            <input type="number" class="form-control text-center quantity-input" name="quantity[]"
                                                   value="${item.quantity}" min="1" step="1">
                                        </td>
                                        <td>
                                            <select class="form-select" name="unit[]">
                                                <option ${item.unit == '式'   ? 'selected' : ''}>式</option>
                                                <option ${item.unit == '個'   ? 'selected' : ''}>個</option>
                                                <option ${item.unit == '本'   ? 'selected' : ''}>本</option>
                                                <option ${item.unit == '枚'   ? 'selected' : ''}>枚</option>
                                                <option ${item.unit == 'ヶ月' ? 'selected' : ''}>ヶ月</option>
                                                <option ${item.unit == '時間' ? 'selected' : ''}>時間</option>
                                                <option ${item.unit == '回'   ? 'selected' : ''}>回</option>
                                                <option ${item.unit == 'セット' ? 'selected' : ''}>セット</option>
                                            </select>
                                        </td>
                                        <td>
                                            <input type="number" class="form-control text-end unit-price-input" name="unitPrice[]"
                                                   value="${item.unitPrice}" min="0" step="1">
                                        </td>
                                        <td class="text-end amount-cell row-amount"
                                            data-amount="${item.amount}">
                                            ¥<fmt:formatNumber xmlns:fmt="jakarta.tags.fmt"
                                                value="${item.amount}" type="number"/>
                                        </td>
                                        <td class="text-center">
                                            <button type="button" class="btn btn-outline-danger btn-remove-row">
                                                <i class="bi bi-dash-lg"></i>
                                            </button>
                                        </td>
                                    </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <!-- 初期行1行 -->
                                    <tr class="item-row">
                                        <td class="text-center row-no text-muted small">1</td>
                                        <td><input type="text" class="form-control" name="itemName[]" placeholder="品目名"></td>
                                        <td><input type="text" class="form-control" name="detail[]" placeholder="詳細（任意）"></td>
                                        <td><input type="number" class="form-control text-center quantity-input" name="quantity[]" value="1" min="1"></td>
                                        <td>
                                            <select class="form-select" name="unit[]">
                                                <option>式</option><option>個</option><option>本</option>
                                                <option>枚</option><option>ヶ月</option><option>時間</option>
                                                <option>回</option><option>セット</option>
                                            </select>
                                        </td>
                                        <td><input type="number" class="form-control text-end unit-price-input" name="unitPrice[]" value="0" min="0"></td>
                                        <td class="text-end amount-cell row-amount">¥0</td>
                                        <td class="text-center">
                                            <button type="button" class="btn btn-outline-danger btn-remove-row">
                                                <i class="bi bi-dash-lg"></i>
                                            </button>
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- ===== 合計サマリー ===== -->
        <div class="row justify-content-end mb-4">
            <div class="col-md-4">
                <div class="summary-box">
                    <div class="summary-row">
                        <span class="label">小計（税抜）</span>
                        <span class="amount-cell" id="subtotal-display">¥0</span>
                    </div>
                    <div class="summary-row">
                        <span class="label">消費税（10%）</span>
                        <span class="amount-cell" id="tax-display">¥0</span>
                    </div>
                    <div class="summary-row">
                        <span class="label fw-bold">合計（税込）</span>
                        <span class="total-amount" id="total-display">¥0</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- ===== 送信ボタン ===== -->
        <div class="d-flex gap-2 justify-content-end">
            <a href="${pageContext.request.contextPath}/estimates"
               class="btn btn-outline-secondary">
                <i class="bi bi-x-circle me-1"></i>キャンセル
            </a>
            <button type="submit" class="btn btn-primary px-4">
                <i class="bi bi-save me-1"></i>
                ${mode == 'edit' ? '更新する' : '作成する'}
            </button>
        </div>

    </form>
</div>

<!-- ===== PDF プレビューモーダル ===== -->
<div class="modal fade" id="pdfModal" tabindex="-1" size="xl">
    <div class="modal-dialog modal-xl">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title"><i class="bi bi-file-pdf me-2 text-danger"></i>PDF プレビュー</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body p-0">
                <div id="pdf-preview" style="min-height:500px; overflow:auto; padding:40px;">
                    <!-- JS で生成 -->
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">閉じる</button>
                <button type="button" class="btn btn-danger" onclick="downloadPdf()">
                    <i class="bi bi-download me-1"></i>PDFダウンロード
                </button>
            </div>
        </div>
    </div>
</div>

<!-- ===== Scripts ===== -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>

<script>
// =============================================
// 明細行テンプレート (jQuery)
// =============================================
function newRowHtml(rowNo) {
    return `
    <tr class="item-row">
        <td class="text-center row-no text-muted small">${rowNo}</td>
        <td><input type="text" class="form-control" name="itemName[]" placeholder="品目名"></td>
        <td><input type="text" class="form-control" name="detail[]" placeholder="詳細（任意）"></td>
        <td><input type="number" class="form-control text-center quantity-input" name="quantity[]" value="1" min="1"></td>
        <td>
            <select class="form-select" name="unit[]">
                <option>式</option><option>個</option><option>本</option>
                <option>枚</option><option>ヶ月</option><option>時間</option>
                <option>回</option><option>セット</option>
            </select>
        </td>
        <td><input type="number" class="form-control text-end unit-price-input" name="unitPrice[]" value="0" min="0"></td>
        <td class="text-end amount-cell row-amount">¥0</td>
        <td class="text-center">
            <button type="button" class="btn btn-outline-danger btn-remove-row">
                <i class="bi bi-dash-lg"></i>
            </button>
        </td>
    </tr>`;
}

// 行番号振り直し
function reNumberRows() {
    $('#item-tbody .item-row').each(function(i) {
        $(this).find('.row-no').text(i + 1);
    });
}

// 金額フォーマット
function fmt(n) {
    return '¥' + Math.round(n).toLocaleString('ja-JP');
}

// 1行の金額計算
function calcRowAmount(row) {
    const qty = parseFloat($(row).find('.quantity-input').val()) || 0;
    const price = parseFloat($(row).find('.unit-price-input').val()) || 0;
    return qty * price;
}

// 合計再計算
function recalcAll() {
    let subtotal = 0;
    $('#item-tbody .item-row').each(function() {
        const amount = calcRowAmount(this);
        $(this).find('.row-amount').text(fmt(amount));
        subtotal += amount;
    });
    const tax   = Math.floor(subtotal * 0.1);
    const total = subtotal + tax;
    $('#subtotal-display').text(fmt(subtotal));
    $('#tax-display').text(fmt(tax));
    $('#total-display').text(fmt(total));
}

$(function() {
    // 初期計算
    recalcAll();

    // 行追加
    $('#addRowBtn').on('click', function() {
        const rowCount = $('#item-tbody .item-row').length + 1;
        $('#item-tbody').append(newRowHtml(rowCount));
        recalcAll();
    });

    // 行削除（イベント委譲）
    $('#item-tbody').on('click', '.btn-remove-row', function() {
        if ($('#item-tbody .item-row').length <= 1) {
            alert('明細行は最低1行必要です。');
            return;
        }
        $(this).closest('.item-row').remove();
        reNumberRows();
        recalcAll();
    });

    // 数量・単価変更時に再計算
    $('#item-tbody').on('input', '.quantity-input, .unit-price-input', function() {
        recalcAll();
    });

    // フォームバリデーション
    $('#estimateForm').on('submit', function(e) {
        let hasItem = false;
        $('#item-tbody .item-row').each(function() {
            const name = $(this).find('input[name="itemName[]"]').val().trim();
            if (name) hasItem = true;
        });
        if (!hasItem) {
            e.preventDefault();
            alert('明細行に品目名を入力してください。');
        }
    });
});

// =============================================
// PDF プレビュー生成
// =============================================
function showPdfPreview() {
    // フォームから現在の値を収集
    const customerName    = $('input[name="customerName"]').val();
    const customerAddress = $('input[name="customerAddress"]').val();
    const estimateNo      = $('input[name="estimateNo"]').val();
    const estimateDate    = $('input[name="estimateDate"]').val();
    const expiryDate      = $('input[name="expiryDate"]').val();
    const title           = $('input[name="title"]').val();
    const remarks         = $('textarea[name="remarks"]').val();
    const status          = $('select[name="status"]').val();

    // 明細収集
    let itemRows = '';
    let subtotal = 0;
    $('#item-tbody .item-row').each(function(i) {
        const name    = $(this).find('input[name="itemName[]"]').val();
        const detail  = $(this).find('input[name="detail[]"]').val();
        const qty     = $(this).find('input[name="quantity[]"]').val();
        const unit    = $(this).find('select[name="unit[]"]').val();
        const price   = parseFloat($(this).find('input[name="unitPrice[]"]').val()) || 0;
        const amount  = (parseFloat(qty) || 0) * price;
        subtotal += amount;
        itemRows += `<tr>
            <td style="text-align:center">${i+1}</td>
            <td>${name}</td>
            <td>${detail}</td>
            <td style="text-align:center">${qty}</td>
            <td style="text-align:center">${unit}</td>
            <td style="text-align:right">¥${price.toLocaleString()}</td>
            <td style="text-align:right">¥${amount.toLocaleString()}</td>
        </tr>`;
    });
    const tax   = Math.floor(subtotal * 0.1);
    const total = subtotal + tax;

    const html = `
    <div style="font-family:'Noto Sans JP',sans-serif; max-width:800px; margin:auto; color:#1e293b;">
        <h2 style="text-align:center; letter-spacing:.15em; font-size:1.5rem; border-bottom:3px double #333; padding-bottom:8px; margin-bottom:20px;">御　見　積　書</h2>
        <table style="width:100%; font-size:.85rem; margin-bottom:16px;">
            <tr>
                <td style="width:50%; vertical-align:top;">
                    <strong>${customerName}</strong> 御中<br>
                    <span style="color:#666; font-size:.8rem">${customerAddress}</span>
                </td>
                <td style="width:50%; text-align:right; vertical-align:top; font-size:.82rem;">
                    見積番号: <strong>${estimateNo}</strong><br>
                    見積日: ${estimateDate}<br>
                    有効期限: ${expiryDate}
                </td>
            </tr>
        </table>
        <div style="background:#f1f5f9; padding:8px 14px; border-radius:6px; margin-bottom:16px;">
            <strong>件名:</strong> ${title}
        </div>
        <table class="pdf-table" style="width:100%; border-collapse:collapse; font-size:.82rem;">
            <thead>
                <tr style="background:#1a56db; color:#fff;">
                    <th style="padding:6px; text-align:center; width:4%">#</th>
                    <th style="padding:6px; width:25%">品目名</th>
                    <th style="padding:6px; width:25%">詳細・仕様</th>
                    <th style="padding:6px; text-align:center; width:8%">数量</th>
                    <th style="padding:6px; text-align:center; width:7%">単位</th>
                    <th style="padding:6px; text-align:right; width:13%">単価</th>
                    <th style="padding:6px; text-align:right; width:13%">金額</th>
                </tr>
            </thead>
            <tbody>${itemRows}</tbody>
        </table>
        <div style="text-align:right; margin-top:12px; font-size:.85rem; border-top:1px solid #ddd; padding-top:10px;">
            小計（税抜）: ¥${subtotal.toLocaleString()}<br>
            消費税（10%）: ¥${tax.toLocaleString()}<br>
            <strong style="font-size:1.1rem; color:#1a56db;">合計（税込）: ¥${total.toLocaleString()}</strong>
        </div>
        <div style="margin-top:16px; padding:10px; border:1px solid #e2e8f0; border-radius:6px; font-size:.8rem; color:#555;">
            <strong>備考:</strong> ${remarks || '（なし）'}
        </div>
    </div>`;

    $('#pdf-preview').html(html);
    new bootstrap.Modal('#pdfModal').show();
}

// =============================================
// PDF ダウンロード (html2canvas + jsPDF)
// =============================================
async function downloadPdf() {
    const { jsPDF } = window.jspdf;
    const element = document.getElementById('pdf-preview');
    const canvas = await html2canvas(element, { scale: 2, useCORS: true });
    const imgData = canvas.toDataURL('image/png');
    const pdf = new jsPDF({ orientation: 'p', unit: 'mm', format: 'a4' });
    const pageWidth  = pdf.internal.pageSize.getWidth();
    const pageHeight = pdf.internal.pageSize.getHeight();
    const imgWidth  = pageWidth - 20;
    const imgHeight = canvas.height * imgWidth / canvas.width;
    pdf.addImage(imgData, 'PNG', 10, 10, imgWidth, Math.min(imgHeight, pageHeight - 20));

    const estimateNo = $('input[name="estimateNo"]').val() || 'estimate';
    pdf.save(`見積書_${estimateNo}.pdf`);
}
</script>
</body>
</html>
