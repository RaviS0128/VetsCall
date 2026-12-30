using System;
using System.Data;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Appointments
{
    public partial class VideoConsults : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "APPOINTMENTS.VIDEO.MANAGE";
        private readonly ZoomVideoService _zoom = new ZoomVideoService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindAppointments();
                BindSessions();
            }
        }

        private void BindAppointments()
        {
            DataTable dt = _zoom.GetUpcomingAppointmentsForVideo(CurrentClinicId);
            ddlAppt.DataSource = dt;
            ddlAppt.DataTextField = "DisplayLabel";
            ddlAppt.DataValueField = "AppointmentID";
            ddlAppt.DataBind();
        }

        private void BindSessions()
        {
            gvSessions.DataSource = _zoom.GetVideoConsults(CurrentClinicId);
            gvSessions.DataBind();
        }

        protected void btnCreateZoom_Click(object sender, EventArgs e)
        {
            long apptId;
            if (!long.TryParse(ddlAppt.SelectedValue, out apptId))
            {
                litStatus.Text = "<div class='vc-alert-err'>Select an appointment first.</div>";
                return;
            }
            int mins = 20;
            int.TryParse(txtDuration.Text.Trim(), out mins);
            ZoomMeetingResult res = _zoom.CreateMeetingForAppointment(
                CurrentClinicId, apptId, txtTopic.Text.Trim(), DateTime.UtcNow.AddMinutes(15), mins, CurrentUserId);

            if (!res.Success)
            {
                litStatus.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(res.ErrorMessage) + "</div>";
                return;
            }
            litStatus.Text = "<div class='vc-alert-ok'>Zoom Meeting #" + Server.HtmlEncode(res.MeetingId) + " created! Join URL: " + Server.HtmlEncode(res.JoinUrl) + "</div>";
            BindSessions();
        }
    }
}