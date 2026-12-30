using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Inventory
{
    public partial class ControlledDrugLog : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "INVENTORY.CONTROLLED.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvDrugs.DataSource = SqlHelper.ExecuteDataTable("SELECT t.TxnID, g.ItemName, t.TxnType, t.QtyDelta, t.ReferenceDoc, t.CreatedAt FROM dbo.StockTransactions t INNER JOIN dbo.GoodsServices g ON g.ItemID=t.ItemID WHERE t.ClinicID=@C ORDER BY t.CreatedAt DESC", CommandType.Text, new SqlParameter("@C", CurrentClinicId)); gvDrugs.DataBind(); }
        }
    }
}