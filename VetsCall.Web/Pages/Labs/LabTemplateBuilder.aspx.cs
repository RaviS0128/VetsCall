using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Labs
{
    public partial class LabTemplateBuilder : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "LABS.TEMPLATES.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvTpl.DataSource = SqlHelper.ExecuteDataTable("SELECT LabTemplateID, TemplateName, FormatType, ColumnCount FROM dbo.LabTemplates WHERE ClinicID=@C", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                gvTpl.DataBind();
            }
        }
    }
}