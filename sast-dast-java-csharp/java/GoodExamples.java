package samples.sastdast;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/**
 * 좋은 코드 예제 / 良いコード例
 *
 * 영상: Java와 C# SAST·DAST 제대로 쓰기
 * BadExamples.java의 각 패턴을 안전하게 바꾼 버전입니다.
 */
public class GoodExamples {

    // ============================================================
    // 1) SQL: 파라미터 바인딩
    //    입력값은 쿼리 구조와 분리되어 데이터로만 취급된다.
    // ============================================================
    public ResultSet findUserGood(Connection conn, String userId) throws Exception {
        String sql = "SELECT * FROM users WHERE id = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, userId);
        return ps.executeQuery();
    }

    // ============================================================
    // 2) XSS: 출력 인코딩
    //    HTML 컨텍스트에 맞게 특수문자를 이스케이프한다.
    //    실무에서는 템플릿 엔진의 자동 이스케이프를 기본으로 켜고,
    //    직접 문자열을 조립할 때만 인코더를 명시적으로 쓴다.
    // ============================================================
    public String greetGood(String name) {
        return "<h1>Hello, " + escapeHtml(name) + "!</h1>";
    }

    private static String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#x27;");
    }

    // ============================================================
    // 3) IDOR 방지: 소유권 검사를 조회 조건에 포함
    //    "주문이 존재하는가"가 아니라 "내 주문인가"를 묻는다.
    //    권한이 없으면 존재 여부도 알려주지 않는 편이 안전하다(404).
    // ============================================================
    public String getOrderGood(long orderId, long currentUserId) {
        // 실제로는: SELECT * FROM orders WHERE id = ? AND owner_id = ?
        // 결과가 없으면 404. 관리자 역할이면 별도 권한 검사를 거친다.
        if (orderId <= 0 || currentUserId <= 0) {
            throw new IllegalArgumentException("invalid id");
        }
        return "order #" + orderId + " (owner checked for user " + currentUserId + ")";
    }

    // ============================================================
    // 4) 비밀은 코드 밖에
    //    환경 변수나 비밀 관리 서비스에서 읽고, 코드에는 참조만 둔다.
    // ============================================================
    public String dbPassword() {
        String password = System.getenv("DB_PASSWORD");
        if (password == null || password.isBlank()) {
            throw new IllegalStateException("DB_PASSWORD is not set");
        }
        return password;
    }
}
