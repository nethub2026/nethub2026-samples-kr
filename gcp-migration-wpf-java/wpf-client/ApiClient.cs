using System;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Threading.Tasks;
// WPF (.NET Framework 4.8) -> Cloud Run HTTPS 접속 예시
public class ApiClient {
  private static readonly HttpClient Http = new HttpClient { Timeout = TimeSpan.FromSeconds(30) };
  private readonly string _baseUrl; // 설정 파일에서 외부화 (app.config / 환경별 설정)
  public ApiClient(string baseUrl) { _baseUrl = baseUrl.TrimEnd('/'); }
  public async Task<string> GetAsync(string path, string accessToken) {
    var req = new HttpRequestMessage(HttpMethod.Get, _baseUrl + path);
    req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
    using (var res = await Http.SendAsync(req)) {
      res.EnsureSuccessStatusCode();
      return await res.Content.ReadAsStringAsync();
    }
  }
}
