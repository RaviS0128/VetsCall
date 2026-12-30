using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Appointments
{
    public partial class AppointmentView : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "APPOINTMENTS.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindSchedule();
        }

        private void BindSchedule()
        {
            gvAppts.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT a.AppointmentID, a.StartDateTime, p.PatientName, CONCAT(c.FirstName,' ',c.LastName) AS ClientName,
                       a.ReasonForVisit, ISNULL(u.FullName,'Unassigned') AS DoctorName, a.Status
                FROM dbo.Appointments a
                INNER JOIN dbo.Patients p ON p.PatientID = a.PatientID
                INNER JOIN dbo.Clients c ON c.ClientID = a.ClientID
                LEFT JOIN dbo.Users u ON u.UserID = a.PrimaryDoctorID
                WHERE a.ClinicID = @C AND CAST(a.StartDateTime AS DATE) = CAST(GETDATE() AS DATE)
                ORDER BY a.StartDateTime;", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
            gvAppts.DataBind();
        }

        protected void gvAppts_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName != "NextStatus") return;
            int rowIndex = Convert.ToInt32(e.CommandArgument);
            long appointmentId = Convert.ToInt64(gvAppts.DataKeys[rowIndex].Value);

            SqlHelper.ExecuteNonQuery(@"
                UPDATE dbo.Appointments
                SET Status = CASE Status
                    WHEN 'BOOKED' THEN 'CHECKIN'
                    WHEN 'CHECKIN' THEN 'WAITING'
                    WHEN 'WAITING' THEN 'ATTENDING'
                    WHEN 'ATTENDING' THEN 'COMPLETED'
                    ELSE 'CHECKIN'
                END,
                UpdatedAt = SYSUTCDATETIME()
                WHERE AppointmentID = @ID AND ClinicID = @C;",
                CommandType.Text,
                new SqlParameter("@ID", appointmentId),
                new SqlParameter("@C", CurrentClinicId));

            BindSchedule();
        }
    }
}