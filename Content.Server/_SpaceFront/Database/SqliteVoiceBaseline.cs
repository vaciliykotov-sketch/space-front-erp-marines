using System;
using System.Data;
using System.Data.Common;
using Microsoft.EntityFrameworkCore;

namespace Content.Server.Database;

/// <summary>
/// Колонка profile.voice на живых серверах уже добавлена руками. Без записи в истории миграций EF
/// попробует создать её второй раз и сервер не запустится, поэтому такую базу отмечаем как уже мигрированную.
/// Новая пустая база проходит миграцию как обычно.
/// </summary>
public static class SqliteVoiceBaseline
{
    private const string MigrationId = "20261130120000_StoriesTTSVoice";
    private const string ProductVersion = "9.0.0";

    public static void Apply(DbContext context)
    {
        var connection = context.Database.GetDbConnection();
        var wasClosed = connection.State != ConnectionState.Open;
        if (wasClosed)
            connection.Open();

        try
        {
            if (Count(connection, "SELECT COUNT(*) FROM sqlite_master WHERE type = 'table' AND name = '__EFMigrationsHistory'") == 0)
                return;

            if (Count(connection, "SELECT COUNT(*) FROM pragma_table_info('profile') WHERE name = 'voice'") == 0)
                return;

            if (Count(connection, $"SELECT COUNT(*) FROM \"__EFMigrationsHistory\" WHERE \"MigrationId\" = '{MigrationId}'") != 0)
                return;

            using var insert = connection.CreateCommand();
            insert.CommandText = $"INSERT INTO \"__EFMigrationsHistory\" (\"MigrationId\", \"ProductVersion\") VALUES ('{MigrationId}', '{ProductVersion}')";
            insert.ExecuteNonQuery();
        }
        finally
        {
            if (wasClosed)
                connection.Close();
        }
    }

    private static long Count(DbConnection connection, string sql)
    {
        using var command = connection.CreateCommand();
        command.CommandText = sql;
        return Convert.ToInt64(command.ExecuteScalar());
    }
}
