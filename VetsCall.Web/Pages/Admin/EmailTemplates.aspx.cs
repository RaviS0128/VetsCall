using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class EmailTemplates : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.EMAIL.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvEmail.DataSource = SqlHelper.ExecuteDataTable("SELECT TemplateID, TemplateKey, Subject, IncludeUnsub FROM dbo.EmailTemplates WHERE ClinicID=@C", CommandType.Text, new SqlParameter("@C", CurrentClinicId)); gvEmail.DataBind(); }
        }
    }
}