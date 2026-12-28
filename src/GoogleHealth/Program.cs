using GoogleHealth;
using Microsoft.Extensions.Hosting;

await HostFactory.Create(args).RunAsync();

namespace GoogleHealth
{
    public static class HostFactory
    {
        public static IHost Create(string[] args) => Host.CreateApplicationBuilder(args).Build();
    }
}
