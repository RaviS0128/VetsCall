using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class FlowSheetService
    {
        public void CompleteCell(long entryId, string value, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_CompleteFlowCellAndCartFee", CommandType.StoredProcedure,
                new SqlParameter("@FlowEntryID", entryId), new SqlParameter("@RecordedValue", value ?? "OK"), new SqlParameter("@UserID", userId));
    }
}