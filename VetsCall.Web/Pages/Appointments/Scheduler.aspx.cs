using System;
using System.Data;
using VetsCall.BAL;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Appointments
{
    public partial class Scheduler : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "APPOINTMENTS.BOOK";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlDoctor.DataSource = SqlHelper.ExecuteDataTable("SELECT UserID, FullName FROM dbo.Users WHERE IsActive=1 ORDER BY FullName", CommandType.Text);
                ddlDoctor.DataTextField = "FullName"; ddlDoctor.DataValueField = "UserID"; ddlDoctor.DataBind();
            }
        }

        protected void btnBook_Click(object sender, EventArgs e)
        {
            var svc = new AppointmentService();
            DateTime start = DateTime.Parse(txtStart.Text);
            DateTime end = start.AddMinutes(int.TryParse(txtMins.Text, out int m) ? m : 20);
            int docId = Convert.ToInt32(ddlDoctor.SelectedValue);
            bool free = svc.IsSlotAvailable(CurrentClinicId, docId, start, end);
            long id = svc.Book(CurrentClinicId, Convert.ToInt32(Session["ActiveClientID"] ?? 1), Convert.ToInt32(Session["ActivePatientID"] ?? 1), docId, start, end, txtReason.Text.Trim(), CurrentUserId);
            litStatus.Text = $"<div class='vc-alert-ok'>Appointment #{id} booked{(free ? "" : " (overbooked slot)")}.</div>";
        }
    }
}