using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using PhongTroAPI.Entities;
using System.Text;
using PhongTroAPI.Services;
using System.Text.Json;
using System.Text.Json.Serialization;

LoadDotEnvIfPresent();

var builder = WebApplication.CreateBuilder(args);

var customApiPort = Environment.GetEnvironmentVariable("API_PORT")
    ?? Environment.GetEnvironmentVariable("PORT");
if (!string.IsNullOrWhiteSpace(customApiPort) &&
    !args.Any(a => a.StartsWith("--urls", StringComparison.OrdinalIgnoreCase)))
{
    builder.WebHost.UseUrls($"http://0.0.0.0:{customApiPort.Trim()}");
}

ApplyConnectionPortOverrides(builder.Configuration);

// NoSQL DB Contexts
builder.Services.AddSingleton<PhongTroAPI.DataAccess.MongoDbContext>();
builder.Services.AddSingleton<PhongTroAPI.DataAccess.Neo4jDbContext>();
builder.Services.AddSingleton<PhongTroAPI.DataAccess.RedisDbContext>();
builder.Services.AddSingleton<PhongTroAPI.DataAccess.ElasticDbContext>();

//  CONFIG CONTROLLERS: Tối ưu hóa cấu hình JSON chống mất trường MaKhach
builder.Services.AddControllers()
    .ConfigureApiBehaviorOptions(options =>
    {
        options.InvalidModelStateResponseFactory = context =>
        {
            var errors = context.ModelState
                .Where(e => e.Value?.Errors.Count > 0)
                .ToDictionary(
                    kvp => kvp.Key,
                    kvp => kvp.Value!.Errors
                        .Select(err => string.IsNullOrWhiteSpace(err.ErrorMessage)
                            ? "Dữ liệu không hợp lệ"
                            : err.ErrorMessage)
                        .ToArray()
                );

            var firstMessage = errors.Values
                .SelectMany(v => v)
                .FirstOrDefault(m => !string.IsNullOrWhiteSpace(m))
                ?? "Dữ liệu đầu vào không hợp lệ";

            return new BadRequestObjectResult(new
            {
                title = "One or more validation errors occurred.",
                status = 400,
                message = firstMessage,
                errors
            });
        };
    })
    .AddJsonOptions(options =>
{
    // 1. Chống vòng lặp vô hạn khi Include các bảng liên kết quan hệ
    options.JsonSerializerOptions.ReferenceHandler = ReferenceHandler.IgnoreCycles;
    
    // 2. Ép giữ nguyên quy tắc đặt tên chữ cái đầu viết thường (camelCase) đồng bộ với Flutter
    options.JsonSerializerOptions.PropertyNamingPolicy = JsonNamingPolicy.CamelCase;
    
    // 3.  Ép buộc trả ra toàn bộ các trường, kể cả khi mang giá trị bằng 0 hoặc null
    options.JsonSerializerOptions.DefaultIgnoreCondition = JsonIgnoreCondition.Never;
});

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// Register NoSQL Repositories
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.ChiSoRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.CoSoRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.CounterRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.HoaDonRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.HopDongRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.KhachThueRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.LichHenRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.NganHangRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.NguoiQuanLyRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.OGhepRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.PhongRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.SuCoRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.TaiKhoanRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.TienIchRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.TinNhanRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Mongo.ThongBaoRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Neo4j.GraphRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Redis.CacheRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Redis.NotificationRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Redis.SessionRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Elastic.AnalyticsRepository>();
builder.Services.AddScoped<PhongTroAPI.Repositories.Elastic.SearchRepository>();

// Register Custom Services
builder.Services.AddScoped<HopDongService>();
builder.Services.AddScoped<OGhepService>();
builder.Services.AddScoped<LichHenService>();
builder.Services.AddScoped<NotificationService>();
builder.Services.AddScoped<SyncService>();
builder.Services.AddScoped<GraphService>();
builder.Services.AddScoped<PhongTroAPI.Services.IInvoiceService, PhongTroAPI.Services.InvoiceService>();
builder.Services.AddScoped<PhongTroAPI.Services.IHoSoService, PhongTroAPI.Services.HoSoService>();

// Register Seeders
builder.Services.AddScoped<PhongTroAPI.SeedData.MongoSeeder>();
builder.Services.AddScoped<PhongTroAPI.SeedData.ElasticSeeder>();
builder.Services.AddScoped<PhongTroAPI.SeedData.Neo4jSeeder>();
builder.Services.AddScoped<PhongTroAPI.SeedData.DataSeeder>();

// ✅ JWT Authentication
var jwtSecret = builder.Configuration["JwtSettings:SecretKey"]!;
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSecret)),
            ValidateIssuer = true,
            ValidIssuer = builder.Configuration["JwtSettings:Issuer"],
            ValidateAudience = true,
            ValidAudience = builder.Configuration["JwtSettings:Audience"],
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero
        };
        options.Events = new JwtBearerEvents
        {
            OnTokenValidated = async context =>
            {
                var authHeader = context.HttpContext.Request.Headers.Authorization.ToString();
                const string bearerPrefix = "Bearer ";
                var rawToken = authHeader.StartsWith(bearerPrefix, StringComparison.OrdinalIgnoreCase)
                    ? authHeader[bearerPrefix.Length..].Trim()
                    : string.Empty;

                if (string.IsNullOrEmpty(rawToken))
                {
                    context.Fail("Thiếu token xác thực.");
                    return;
                }

                var sessionRepo = context.HttpContext.RequestServices
                    .GetRequiredService<PhongTroAPI.Repositories.Redis.SessionRepository>();
                var sessionUserId = await sessionRepo.GetSessionAsync(rawToken);
                if (string.IsNullOrEmpty(sessionUserId))
                {
                    context.Fail("Phiên đăng nhập đã hết hạn hoặc đã đăng xuất.");
                }
            },
            OnChallenge = async context =>
            {
                context.HandleResponse();
                context.Response.StatusCode = StatusCodes.Status401Unauthorized;
                context.Response.ContentType = "application/json; charset=utf-8";
                await context.Response.WriteAsync(
                    JsonSerializer.Serialize(new
                    {
                        message = "Phiên đăng nhập đã hết hạn hoặc đã đăng xuất."
                    }));
            }
        };
    });

//  THÊM CORS CHO FLUTTER WEB
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowFlutterWeb", policy =>
    {
        policy
            .AllowAnyOrigin()
            .AllowAnyHeader()
            .AllowAnyMethod();
    });
});

var app = builder.Build();

// Seed Data
using (var scope = app.Services.CreateScope())
{
    var seeder = scope.ServiceProvider.GetRequiredService<PhongTroAPI.SeedData.DataSeeder>();
    await seeder.SeedAllAsync();
}

// Swagger
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// Middleware
app.UseCors("AllowFlutterWeb");
app.UseStaticFiles();

app.UseAuthentication(); 
app.UseAuthorization();

app.MapControllers();

app.Run();

static void LoadDotEnvIfPresent()
{
    var dir = new DirectoryInfo(Directory.GetCurrentDirectory());
    for (var depth = 0; depth < 5 && dir != null; depth++, dir = dir.Parent)
    {
        var envPath = Path.Combine(dir.FullName, ".env");
        if (!File.Exists(envPath)) continue;

        foreach (var rawLine in File.ReadAllLines(envPath))
        {
            var line = rawLine.Trim();
            if (string.IsNullOrEmpty(line) || line.StartsWith('#')) continue;

            var eqIndex = line.IndexOf('=');
            if (eqIndex <= 0) continue;

            var key = line[..eqIndex].Trim();
            var value = line[(eqIndex + 1)..].Trim();
            if (value.Length >= 2 &&
                ((value.StartsWith('"') && value.EndsWith('"')) ||
                 (value.StartsWith('\'') && value.EndsWith('\''))))
            {
                value = value[1..^1];
            }

            if (string.IsNullOrEmpty(Environment.GetEnvironmentVariable(key)))
            {
                Environment.SetEnvironmentVariable(key, value);
            }
        }
        break;
    }
}

static void ApplyConnectionPortOverrides(IConfiguration configuration)
{
    ApplyUriConnectionOverride(
        configuration,
        configKey: "ConnectionStrings:MongoDb",
        fullEnvKey: "ConnectionStrings__MongoDb",
        hostEnvKey: "MONGO_HOST",
        portEnvKey: "MONGO_PORT",
        defaultValue: "mongodb://localhost:27017/",
        keepFullUri: true);

    ApplyUriConnectionOverride(
        configuration,
        configKey: "ConnectionStrings:Neo4j",
        fullEnvKey: "ConnectionStrings__Neo4j",
        hostEnvKey: "NEO4J_HOST",
        portEnvKey: "NEO4J_BOLT_PORT",
        defaultValue: "bolt://localhost:7687",
        keepFullUri: false);

    ApplyUriConnectionOverride(
        configuration,
        configKey: "ConnectionStrings:Elasticsearch",
        fullEnvKey: "ConnectionStrings__Elasticsearch",
        hostEnvKey: "ELASTIC_HOST",
        portEnvKey: "ELASTIC_PORT",
        defaultValue: "http://localhost:9200",
        keepFullUri: false);

    if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("ConnectionStrings__Redis")))
    {
        var redisHost = Environment.GetEnvironmentVariable("REDIS_HOST")?.Trim();
        var redisPortRaw = Environment.GetEnvironmentVariable("REDIS_PORT")?.Trim();
        if (!string.IsNullOrEmpty(redisHost) || !string.IsNullOrEmpty(redisPortRaw))
        {
            var raw = configuration["ConnectionStrings:Redis"] ?? "localhost:6379";
            var parts = raw.Split(',', StringSplitOptions.TrimEntries);
            var endpoint = parts[0];
            var lastColon = endpoint.LastIndexOf(':');
            var currentHost = lastColon > 0 ? endpoint[..lastColon] : endpoint;
            var currentPort = lastColon > 0 ? endpoint[(lastColon + 1)..] : "6379";

            var nextHost = !string.IsNullOrEmpty(redisHost) ? redisHost : currentHost;
            var nextPort = int.TryParse(redisPortRaw, out var rp) && rp > 0 ? rp.ToString() : currentPort;
            parts[0] = $"{nextHost}:{nextPort}";
            configuration["ConnectionStrings:Redis"] = string.Join(",", parts);
        }
    }
}

static void ApplyUriConnectionOverride(
    IConfiguration configuration,
    string configKey,
    string fullEnvKey,
    string hostEnvKey,
    string portEnvKey,
    string defaultValue,
    bool keepFullUri)
{
    if (!string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable(fullEnvKey))) return;

    var hostOverride = Environment.GetEnvironmentVariable(hostEnvKey)?.Trim();
    var portOverride = Environment.GetEnvironmentVariable(portEnvKey)?.Trim();
    if (string.IsNullOrEmpty(hostOverride) && string.IsNullOrEmpty(portOverride)) return;

    var raw = configuration[configKey] ?? defaultValue;
    var ub = new UriBuilder(raw);
    if (!string.IsNullOrEmpty(hostOverride))
    {
        ub.Host = hostOverride;
    }
    if (int.TryParse(portOverride, out var parsedPort) && parsedPort > 0)
    {
        ub.Port = parsedPort;
    }

    configuration[configKey] = keepFullUri
        ? ub.Uri.ToString()
        : ub.Uri.GetLeftPart(UriPartial.Authority);
}