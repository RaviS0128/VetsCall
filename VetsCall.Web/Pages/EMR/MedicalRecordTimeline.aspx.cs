using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.EMR
{
    public partial class MedicalRecordTimeline : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "EMR.TIMELINE.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["ActivePatientID"] != null)
            {
                int patId = Convert.ToInt32(Session["ActivePatientID"]);
                rptProblems.DataSource = SqlHelper.ExecuteDataTable(
                    "SELECT MedicalRecordID, RecordName FROM dbo.MedicalRecords WHERE PatientID=@P ORDER BY IsDefaultRecord DESC, CreatedAt DESC",
                    CommandType.Text, new SqlParameter("@P", patId));
                rptProblems.DataBind();

                rptReminders.DataSource = SqlHelper.ExecuteDataTable(
                    "SELECT ReminderTitle, DueDate, Status FROM dbo.PatientReminders WHERE PatientID=@P AND Status IN ('DUE','OVERDUE','EXPIRED') ORDER BY DueDate ASC",
                    CommandType.Text, new SqlParameter("@P", patId));
                rptReminders.DataBind();

                rptTimeline.DataSource = SqlHelper.ExecuteDataTable(@"
                    SELECT LEFT(s.EntryType, 3) AS BadgeCode, s.VisitDate, s.EntryType, s.ContentText,
                           ua.FullName AS AuthorName, uc.FullName AS ClinicianName
                    FROM dbo.SoapEntries s
                    INNER JOIN dbo.Users ua ON ua.UserID = s.AuthorID
                    INNER JOIN dbo.Users uc ON uc.UserID = s.ClinicianID
                    WHERE s.PatientID = @P
                    ORDER BY s.VisitDate DESC;",
                    CommandType.Text, new SqlParameter("@P", patId));
                rptTimeline.DataBind();
            }
        }
    }
}