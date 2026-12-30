using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Reports
{
    public partial class ReportCatalog : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "REPORTS.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvCat.DataSource = SqlHelper.ExecuteDataTable("SELECT ReportID, Category, ReportName, ProcedureName FROM dbo.ReportCatalog WHERE IsActive=1 ORDER BY Category", CommandType.Text); gvCat.DataBind(); }
        }
    }
}