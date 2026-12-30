using System;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public static class SecurityHelper
    {
        public static (string Hash, string Salt) HashPassword(string plain)
        {
            byte[] salt = new byte[16];
            using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(salt);
            using (var pbkdf2 = new Rfc2898DeriveBytes(plain, salt, 100000, HashAlgorithmName.SHA256))
                return (Convert.ToBase64String(pbkdf2.GetBytes(32)), Convert.ToBase64String(salt));
        }

        public static bool VerifyPassword(string plain, string storedHash, string storedSalt)
        {
            byte[] salt = Convert.FromBase64String(storedSalt);
            byte[] expected = Convert.FromBase64String(storedHash);
            using (var pbkdf2 = new Rfc2898DeriveBytes(plain, salt, 100000, HashAlgorithmName.SHA256))
            {
                byte[] actual = pbkdf2.GetBytes(32);
                if (actual.Length != expected.Length) return false;
                int diff = 0;
                for (int i = 0; i < actual.Length; i++) diff |= actual[i] ^ expected[i];
                return diff == 0;
            }
        }

        public static bool HasPermission(int roleId, string key, string action = "VIEW")
        {
            const string sql = @"SELECT TOP 1 CASE @Action WHEN 'VIEW' THEN rp.CanView WHEN 'ADD' THEN rp.CanAdd
                                 WHEN 'EDIT' THEN rp.CanEdit WHEN 'DELETE' THEN rp.CanDelete WHEN 'APPROVE' THEN rp.CanApprove ELSE 0 END
                                 FROM dbo.RolePermissions rp INNER JOIN dbo.AppMenus m ON m.MenuID = rp.MenuID
                                 WHERE rp.RoleID = @RoleID AND m.PermissionKey = @Key;";
            object res = SqlHelper.ExecuteScalar(sql, CommandType.Text,
                new SqlParameter("@RoleID", roleId),
                new SqlParameter("@Key", key),
                new SqlParameter("@Action", action.ToUpperInvariant()));
            return res != null && Convert.ToBoolean(res);
        }
    }
}