using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.EMR
{
    public partial class DynamicFormTemplates : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "EMR.TEMPLATES.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvTpl.DataSource = SqlHelper.ExecuteDataTable("SELECT TemplateID, TemplateType, TemplateName, IsActive FROM dbo.EmrFormTemplates WHERE ClinicID=@C", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                gvTpl.DataBind();
            }
        }
    }
}