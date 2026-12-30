using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.EMR
{
    public partial class ExamCharts : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "EMR.CHARTS.EDIT";

        protected void btnSaveChart_Click(object sender, EventArgs e)
        {
            string b64 = hfImageBase64.Value;
            if (string.IsNullOrEmpty(b64) || !b64.Contains(",")) return;
            byte[] bytes = Convert.FromBase64String(b64.Split(',')[1]);

            string folder = Server.MapPath("~/Uploads/ExamCharts/");
            Directory.CreateDirectory(folder);
            string file = $"{Guid.NewGuid()}.png";
            File.WriteAllBytes(Path.Combine(folder, file), bytes);

            SqlHelper.ExecuteNonQuery(@"
                INSERT INTO dbo.ExamChartAnnotations (MedicalRecordID, PatientID, ChartType, CanvasPngPath, AnnotationNotes, ClinicianID)
                VALUES (1, @Pat, @Type, @Path, @Notes, @Doc);",
                CommandType.Text,
                new SqlParameter("@Pat", Convert.ToInt32(Session["ActivePatientID"] ?? 1)),
                new SqlParameter("@Type", hfChartType.Value),
                new SqlParameter("@Path", "~/Uploads/ExamCharts/" + file),
                new SqlParameter("@Notes", txtNotes.Text.Trim()),
                new SqlParameter("@Doc", CurrentUserId));

            litStatus.Text = $"<div class='vc-alert-ok'>{hfChartType.Value} chart saved to EMR successfully!</div>";
        }
    }
}