package com.estimate.servlet;

import com.estimate.model.Estimate;
import com.estimate.service.EstimateService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

/**
 * 見積一覧サーブレット
 * GET /estimates → 一覧表示
 */
@WebServlet("/estimates")
public class EstimateListServlet extends HttpServlet {

    private final EstimateService service = new EstimateService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        // 全件取得
        List<Estimate> estimates = service.findAll(getServletContext());

        // ステータスフィルタ（任意）
        String filterStatus = req.getParameter("status");
        if (filterStatus != null && !filterStatus.isEmpty()) {
            estimates = estimates.stream()
                .filter(e -> filterStatus.equals(e.getStatus()))
                .collect(java.util.stream.Collectors.toList());
        }

        // メッセージ（リダイレクト後のフラッシュメッセージ）
        String message = (String) req.getSession().getAttribute("flashMessage");
        if (message != null) {
            req.setAttribute("flashMessage", message);
            req.getSession().removeAttribute("flashMessage");
        }

        req.setAttribute("estimates", estimates);
        req.setAttribute("filterStatus", filterStatus);
        req.getRequestDispatcher("/jsp/list.jsp").forward(req, resp);
    }
}
