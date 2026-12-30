using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Inventory
{
    public partial class ShrinkAndExpiry : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "INVENTORY.SHRINK.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvShrink.DataSource = SqlHelper.ExecuteDataTable("SELECT ShrinkID, ItemID, ShrinkQty, UnitCost, Reason, Remarks, CreatedAt FROM dbo.ShrinkLogs WHERE ClinicID=@C ORDER BY CreatedAt DESC", CommandType.Text, new SqlParameter("@C", CurrentClinicId)); gvShrink.DataBind(); }
        }
    }
}