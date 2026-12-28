using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.VisualStudio.TestTools.UnitTesting;

[assembly: Parallelize(Scope = ExecutionScope.ClassLevel)]

[TestClass]
public class Smoke
{
    [TestMethod]
    public async Task HealthResponds()
    {
        await using var factory = new WebApplicationFactory<Program>();
        using var client = factory.CreateClient();
        Assert.AreEqual("{\"status\":\"ok\"}", await client.GetStringAsync("/api/health"));
    }

    [TestMethod]
    public async Task WorkersStop()
    {
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(10));
        using var google = GoogleHealth.HostFactory.Create([]);
        using var timeline = Projection.HostFactory.Create([]);
        foreach (var host in new[] { google, timeline })
        {
            await host.StartAsync(timeout.Token);
            await host.StopAsync(timeout.Token);
        }
    }
}
