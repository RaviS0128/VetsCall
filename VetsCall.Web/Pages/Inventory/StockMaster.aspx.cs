using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Inventory
{
    public partial class StockMaster : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "INVENTORY.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvStock.DataSource = SqlHelper.ExecuteDataTable("SELECT g.ItemName, b.BatchNumber, b.ExpiryDate, b.QtyOnHand, b.PurchaseCost, b.MrpPrice FROM dbo.StockBatches b INNER JOIN dbo.GoodsServices g ON g.ItemID=b.ItemID WHERE b.ClinicID=@C ORDER BY b.ExpiryDate ASC", CommandType.Text, new SqlParameter("@C", CurrentClinicId)); gvStock.DataBind(); }
        }
    }
}