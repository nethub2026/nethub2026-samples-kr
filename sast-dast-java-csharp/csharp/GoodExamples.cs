using System.Data.SqlClient;
using System.Net;

namespace Samples.SastDast;

/// <summary>
/// 좋은 코드 예제 / 良いコード例
///
/// 영상: Java와 C# SAST·DAST 제대로 쓰기
/// BadExamples.cs의 각 패턴을 안전하게 바꾼 버전입니다.
/// </summary>
public class GoodExamples
{
    // ============================================================
    // 1) SQL: 파라미터 바인딩
    //    입력값은 쿼리 구조와 분리되어 데이터로만 취급된다.
    //    EF Core를 쓴다면 LINQ/FromSqlInterpolated도 파라미터화되지만,
    //    FromSqlRaw에 문자열을 조립해 넣으면 다시 인젝션이 된다.
    // ============================================================
    public SqlDataReader FindUserGood(SqlConnection conn, string userId)
    {
        const string sql = "SELECT * FROM Users WHERE Id = @id";
        var cmd = new SqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("@id", userId);
        return cmd.ExecuteReader();
    }

    // ============================================================
    // 2) XSS: 출력 인코딩
    //    Razor에서는 @name 자동 인코딩을 그대로 쓰고 Html.Raw을 피한다.
    //    직접 조립해야 하면 HtmlEncode로 이스케이프한다.
    // ============================================================
    public string GreetGood(string name)
    {
        return $"<h1>Hello, {WebUtility.HtmlEncode(name)}!</h1>";
    }

    // ============================================================
    // 3) IDOR 방지: 소유권 검사를 조회 조건에 포함
    //    "주문이 존재하는가"가 아니라 "내 주문인가"를 묻는다.
    //    권한이 없으면 존재 여부도 알려주지 않는 편이 안전하다(404).
    // ============================================================
    public string GetOrderGood(long orderId, long currentUserId)
    {
        // 실제로는: SELECT * FROM Orders WHERE Id = @id AND OwnerId = @ownerId
        // 결과가 없으면 404. 관리자 역할이면 별도 권한 검사를 거친다.
        if (orderId <= 0 || currentUserId <= 0)
        {
            throw new ArgumentException("invalid id");
        }

        return $"order #{orderId} (owner checked for user {currentUserId})";
    }

    // ============================================================
    // 4) 비밀은 코드 밖에
    //    환경 변수/구성/비밀 관리 서비스에서 읽고, 코드에는 참조만 둔다.
    //    ASP.NET Core에서는 IConfiguration + User Secrets(개발) /
    //    Key Vault 등(운영) 조합을 쓴다.
    // ============================================================
    public string DbPassword()
    {
        var password = Environment.GetEnvironmentVariable("DB_PASSWORD");
        if (string.IsNullOrWhiteSpace(password))
        {
            throw new InvalidOperationException("DB_PASSWORD is not set");
        }

        return password;
    }
}
