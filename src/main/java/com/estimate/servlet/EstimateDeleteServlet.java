package com.estimate.servlet;

import com.estimate.service.EstimateService;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * 見積削除サーブレット
 * POST /estimates/delete → 削除処理
 */
@WebServlet("/estimates/delete")
public class EstimateDeleteServlet extends HttpServlet {

    private final EstimateService service = new EstimateService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String id = req.getParameter("id");
        if (id != null && !id.isEmpty()) {
            boolean deleted = service.delete(getServletContext(), id);
            if (deleted) {
                req.getSession().setAttribute("flashMessage", "見積を削除しました。");
            } else {
                req.getSession().setAttribute("flashMessage", "削除に失敗しました。");
            }
        }

        resp.sendRedirect(req.getContextPath() + "/estimates");
    }
}
