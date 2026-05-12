package com.estimate.servlet;

import com.estimate.model.Estimate;
import com.estimate.model.EstimateItem;
import com.estimate.service.EstimateService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * 見積編集サーブレット
 * GET  /estimates/edit?id=xxx → 編集フォーム表示
 * POST /estimates/edit        → 更新処理
 */
@WebServlet("/estimates/edit")
public class EstimateEditServlet extends HttpServlet {

    private final EstimateService service = new EstimateService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String id = req.getParameter("id");
        if (id == null || id.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/estimates");
            return;
        }

        Estimate estimate = service.findById(getServletContext(), id);
        if (estimate == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "見積が見つかりません: " + id);
            return;
        }

        req.setAttribute("estimate", estimate);
        req.setAttribute("mode", "edit");
        req.getRequestDispatcher("/jsp/form.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String id = req.getParameter("id");
        Estimate estimate = service.findById(getServletContext(), id);
        if (estimate == null) {
            estimate = new Estimate();
        }
        estimate.setId(id);

        bindEstimate(req, estimate);

        // バリデーション
        List<String> errors = validate(estimate);
        if (!errors.isEmpty()) {
            req.setAttribute("estimate", estimate);
            req.setAttribute("errors", errors);
            req.setAttribute("mode", "edit");
            req.getRequestDispatcher("/jsp/form.jsp").forward(req, resp);
            return;
        }

        service.save(getServletContext(), estimate);

        req.getSession().setAttribute("flashMessage", "見積を更新しました。");
        resp.sendRedirect(req.getContextPath() + "/estimates");
    }

    private void bindEstimate(HttpServletRequest req, Estimate estimate) {
        estimate.setEstimateNo(req.getParameter("estimateNo"));
        estimate.setCustomerName(req.getParameter("customerName"));
        estimate.setCustomerAddress(req.getParameter("customerAddress"));
        estimate.setTitle(req.getParameter("title"));
        estimate.setRemarks(req.getParameter("remarks"));
        estimate.setStatus(req.getParameter("status") != null
            ? req.getParameter("status") : "draft");

        String estimateDateStr = req.getParameter("estimateDate");
        if (estimateDateStr != null && !estimateDateStr.isEmpty()) {
            estimate.setEstimateDate(LocalDate.parse(estimateDateStr));
        }
        String expiryDateStr = req.getParameter("expiryDate");
        if (expiryDateStr != null && !expiryDateStr.isEmpty()) {
            estimate.setExpiryDate(LocalDate.parse(expiryDateStr));
        }

        String[] itemNames  = req.getParameterValues("itemName[]");
        String[] details    = req.getParameterValues("detail[]");
        String[] quantities = req.getParameterValues("quantity[]");
        String[] units      = req.getParameterValues("unit[]");
        String[] unitPrices = req.getParameterValues("unitPrice[]");

        List<EstimateItem> items = new ArrayList<>();
        if (itemNames != null) {
            for (int i = 0; i < itemNames.length; i++) {
                if (itemNames[i] == null || itemNames[i].trim().isEmpty()) continue;
                EstimateItem item = new EstimateItem();
                item.setLineNo(i + 1);
                item.setItemName(itemNames[i].trim());
                item.setDetail(details != null && i < details.length ? details[i] : "");
                item.setUnit(units != null && i < units.length ? units[i] : "式");
                try {
                    item.setQuantity(quantities != null && i < quantities.length
                        ? Integer.parseInt(quantities[i]) : 1);
                    item.setUnitPrice(unitPrices != null && i < unitPrices.length
                        ? Long.parseLong(unitPrices[i].replace(",", "")) : 0L);
                } catch (NumberFormatException e) {
                    item.setQuantity(1);
                    item.setUnitPrice(0L);
                }
                items.add(item);
            }
        }
        estimate.setItems(items);
    }

    private List<String> validate(Estimate estimate) {
        List<String> errors = new ArrayList<>();
        if (estimate.getCustomerName() == null || estimate.getCustomerName().trim().isEmpty()) {
            errors.add("顧客名は必須です。");
        }
        if (estimate.getTitle() == null || estimate.getTitle().trim().isEmpty()) {
            errors.add("件名は必須です。");
        }
        if (estimate.getEstimateDate() == null) {
            errors.add("見積日は必須です。");
        }
        if (estimate.getItems().isEmpty()) {
            errors.add("明細行を1行以上入力してください。");
        }
        return errors;
    }
}
