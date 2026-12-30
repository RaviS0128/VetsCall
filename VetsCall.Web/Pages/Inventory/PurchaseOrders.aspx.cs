using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Inventory
{
    public partial class PurchaseOrders : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "INVENTORY.PO.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvPo.DataSource = SqlHelper.ExecuteDataTable("SELECT PoID, PoNumber, Status, OrderDate, TotalAmount FROM dbo.PurchaseOrders WHERE ClinicID=@C ORDER BY OrderDate DESC", CommandType.Text, new SqlParameter("@C", CurrentClinicId)); gvPo.DataBind(); }
        }
    }
}