using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Warehouse
{
    public partial class TransferOrders : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CW.TO.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvTo.DataSource = SqlHelper.ExecuteDataTable("SELECT TransferID, TransferNumber, FromClinicID, ToClinicID, Status FROM dbo.TransferOrders", CommandType.Text); gvTo.DataBind(); }
        }
    }
}