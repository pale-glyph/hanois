using Microsoft.Extensions.Hosting;
using Projection;

await HostFactory.Create(args).RunAsync();

namespace Projection
{
    public static class HostFactory
    {
        public static IHost Create(string[] args) => Host.CreateApplicationBuilder(args).Build();
    }
}
