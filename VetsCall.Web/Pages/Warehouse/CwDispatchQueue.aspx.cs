using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Warehouse
{
    public partial class CwDispatchQueue : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CW.DISPATCH.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvDisp.DataSource = SqlHelper.ExecuteDataTable("SELECT DispatchID, WarehouseID, ToClinicID, CourierAwB, Status, DispatchedAt FROM dbo.WarehouseDispatches ORDER BY DispatchedAt DESC", CommandType.Text); gvDisp.DataBind(); }
        }
    }
}