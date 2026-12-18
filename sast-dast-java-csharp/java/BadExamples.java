package samples.sastdast;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;

/**
 * 나쁜 코드 예제 (교육용) / 悪いコード例（教育用）
 *
 * 영상: Java와 C# SAST·DAST 제대로 쓰기
 * SAST 도구가 잡아내야 하는 대표적인 취약 패턴들입니다.
 * 실제 프로젝트에 복사하지 마세요. 좋은 코드는 GoodExamples.java 참고.
 */
public class BadExamples {

    // ============================================================
    // 1) SQL 인젝션: 문자열 연결로 쿼리 조립
    //    userId에 "' OR '1'='1" 같은 값을 넣으면 쿼리 의미가 바뀐다.
    // ============================================================
    public ResultSet findUserBad(Connection conn, String userId) throws Exception {
        String sql = "SELECT * FROM users WHERE id = '" + userId + "'";
        Statement stmt = conn.createStatement();
        return stmt.executeQuery(sql);
    }

    // ============================================================
    // 2) XSS: 사용자 입력을 인코딩 없이 HTML에 출력
    //    name에 <script>...</script>가 들어오면 그대로 실행된다.
    // ============================================================
    public String greetBad(String name) {
        return "<h1>Hello, " + name + "!</h1>";
    }

    // ============================================================
    // 3) IDOR: ID만으로 조회하고 소유자를 확인하지 않음
    //    로그인한 사용자가 남의 주문 ID를 넣으면 남의 주문이 보인다.
    //    (Internal DAST에서 역할별 계정으로 검사하는 대표 항목)
    // ============================================================
    public String getOrderBad(long orderId) {
        // TODO: 실제로는 DB 조회. 현재 로그인 사용자와의 소유 관계 검사가 없다.
        return "order #" + orderId + " (owner not checked)";
    }

    // ============================================================
    // 4) 하드코딩된 비밀
    //    저장소에 들어간 비밀번호/API 키는 유출된 것으로 취급해야 한다.
    // ============================================================
    private static final String DB_PASSWORD = "hardcoded-password-do-not-do-this";
    private static final String API_KEY = "sk-example-hardcoded-key";
}
