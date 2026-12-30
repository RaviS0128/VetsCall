using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.EMR
{
    public partial class MedicalRecordFolder : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "EMR.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["ActivePatientID"] != null)
            {
                gvFolders.DataSource = SqlHelper.ExecuteDataTable("SELECT MedicalRecordID, RecordName, CaseStatus, IsLocked, CreatedAt FROM dbo.MedicalRecords WHERE PatientID=@P ORDER BY CreatedAt DESC",
                    CommandType.Text, new SqlParameter("@P", Session["ActivePatientID"]));
                gvFolders.DataBind();
            }
        }
    }
}