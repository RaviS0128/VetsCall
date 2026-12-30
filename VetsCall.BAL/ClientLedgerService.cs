using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ClientLedgerService
    {
        public DataTable GetLedger(int clientId) =>
            SqlHelper.ExecuteDataTable("SELECT EntryType, RefDocNo, DebitAmount, CreditAmount, RunningBalance, CreatedAt FROM dbo.ClientLedger WHERE ClientID=@C ORDER BY CreatedAt DESC",
                CommandType.Text, new SqlParameter("@C", clientId));
    }
}