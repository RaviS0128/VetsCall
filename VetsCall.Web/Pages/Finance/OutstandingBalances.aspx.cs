using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Finance
{
    public partial class OutstandingBalances : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "FINANCE.AR.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvAr.DataSource = SqlHelper.ExecuteDataTable("dbo.usp_GetArAgeingReport", CommandType.StoredProcedure, new SqlParameter("@ClinicID", CurrentClinicId)); gvAr.DataBind(); }
        }
    }
}