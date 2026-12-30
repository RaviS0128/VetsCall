using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Warehouse
{
    public partial class TransferRequests : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CW.TR.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvTr.DataSource = SqlHelper.ExecuteDataTable("SELECT TrID, FromClinicID, ToClinicID, ItemID, RequestedQty, AcceptedQty, Status FROM dbo.TransferRequests ORDER BY RequestedAt DESC", CommandType.Text); gvTr.DataBind(); }
        }
    }
}