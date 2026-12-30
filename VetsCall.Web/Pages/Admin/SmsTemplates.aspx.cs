using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class SmsTemplates : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.SMS.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvSms.DataSource = SqlHelper.ExecuteDataTable("SELECT TemplateID, TemplateKey, BodyText, DltTemplateId FROM dbo.SmsTemplates WHERE ClinicID=@C", CommandType.Text, new SqlParameter("@C", CurrentClinicId)); gvSms.DataBind(); }
        }
    }
}