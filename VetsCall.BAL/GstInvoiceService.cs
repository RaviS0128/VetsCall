using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class CheckoutLineInput
    {
        public int ItemId { get; set; }
        public string ItemName { get; set; }
        public string ItemType { get; set; } // SERVICE or GOODS
        public string HsnSacCode { get; set; }
        public decimal Quantity { get; set; }
        public decimal UnitFee { get; set; }
        public decimal ServiceFee { get; set; }
        public decimal DiscountPct { get; set; }
        public decimal GstRatePct { get; set; }
        public bool IsPriceInclusiveTax { get; set; } = true;
        public bool IsInventoryTracked { get; set; }
        public int? DoctorId { get; set; }
    }

    public class SplitInvoiceResult
    {
        public string ServiceInvoiceNumber { get; set; }
        public string GoodsInvoiceNumber { get; set; }
        public decimal ServiceGrandTotal { get; set; }
        public decimal GoodsGrandTotal { get; set; }
    }

    public class GstInvoiceService
    {
        public SplitInvoiceResult GenerateSplitInvoices(
            int clinicId, int? clientId, int? patientId,
            string clinicState, string clientState, string clientGstin,
            string fy, int userId, List<CheckoutLineInput> lines)
        {
            bool isInter = !string.Equals(clinicState, clientState, StringComparison.OrdinalIgnoreCase);
            var groupId = Guid.NewGuid();
            var result = new SplitInvoiceResult();

            var srv = lines.Where(x => x.ItemType == "SERVICE").ToList();
            var gds = lines.Where(x => x.ItemType == "GOODS").ToList();

            SqlHelper.ExecuteInTransaction((conn, tx) =>
            {
                if (srv.Any())
                {
                    var res = CreateOne(conn, tx, clinicId, clientId, patientId, groupId, "SERVICE", fy, clientState, isInter, clientGstin, userId, srv);
                    result.ServiceInvoiceNumber = res.Number;
                    result.ServiceGrandTotal = res.Total;
                }
                if (gds.Any())
                {
                    var res = CreateOne(conn, tx, clinicId, clientId, patientId, groupId, "GOODS", fy, clientState, isInter, clientGstin, userId, gds);
                    result.GoodsInvoiceNumber = res.Number;
                    result.GoodsGrandTotal = res.Total;
                    foreach (var item in gds.Where(x => x.IsInventoryTracked))
                    {
                        SqlHelper.ExecuteNonQuery("dbo.usp_DispenseStockFIFO", CommandType.StoredProcedure, conn, tx,
                            new SqlParameter("@ClinicID", clinicId),
                            new SqlParameter("@ItemID", item.ItemId),
                            new SqlParameter("@QtyRequired", item.Quantity),
                            new SqlParameter("@ReferenceDoc", res.Number),
                            new SqlParameter("@UserID", userId));
                    }
                }
            });
            return result;
        }

        private (string Number, decimal Total) CreateOne(SqlConnection conn, SqlTransaction tx,
            int clinicId, int? clientId, int? patientId, Guid groupId, string category,
            string fy, string pos, bool isInter, string gstin, int userId, List<CheckoutLineInput> items)
        {
            string invNo;
            using (var cmd = new SqlCommand("dbo.usp_GetNextInvoiceNumber", conn, tx) { CommandType = CommandType.StoredProcedure })
            {
                cmd.Parameters.AddWithValue("@ClinicID", clinicId);
                cmd.Parameters.AddWithValue("@FinancialYear", fy);
                cmd.Parameters.AddWithValue("@InvoiceCategory", category);
                var pOut = new SqlParameter("@NextNumber", SqlDbType.NVarChar, 40) { Direction = ParameterDirection.Output };
                cmd.Parameters.Add(pOut);
                cmd.ExecuteNonQuery();
                invNo = pOut.Value.ToString();
            }

            decimal totalTaxable = 0, totalCgst = 0, totalSgst = 0, totalIgst = 0;
            foreach (var it in items)
            {
                decimal gross = (it.Quantity * it.UnitFee) + it.ServiceFee;
                decimal net = gross - Math.Round(gross * (it.DiscountPct / 100m), 2);
                decimal taxable = (it.IsPriceInclusiveTax && it.GstRatePct > 0)
                    ? Math.Round(net / (1m + it.GstRatePct / 100m), 2) : net;
                decimal tax = (it.IsPriceInclusiveTax && it.GstRatePct > 0)
                    ? net - taxable : Math.Round(taxable * (it.GstRatePct / 100m), 2);

                totalTaxable += taxable;
                if (isInter) totalIgst += tax;
                else { decimal half = Math.Round(tax / 2m, 2); totalCgst += half; totalSgst += (tax - half); }
            }

            decimal exact = totalTaxable + totalCgst + totalSgst + totalIgst;
            decimal grand = Math.Round(exact, 0, MidpointRounding.AwayFromZero);

            SqlHelper.ExecuteNonQuery(@"
                INSERT INTO dbo.Invoices (InvoiceNumber, InvoiceCategory, ClinicID, ClientID, PatientID, ParentCheckoutGroup,
                    PlaceOfSupplyState, IsInterState, ClientGSTIN, TaxableTotal, CgstTotal, SgstTotal, IgstTotal, RoundOff, GrandTotal, CreatedBy)
                VALUES (@No, @Cat, @Clinic, @Client, @Pat, @Grp, @Pos, @Inter, @Gstin, @Tax, @C, @S, @I, @Rnd, @Grand, @Uid);",
                CommandType.Text, conn, tx,
                new SqlParameter("@No", invNo), new SqlParameter("@Cat", category),
                new SqlParameter("@Clinic", clinicId), new SqlParameter("@Client", (object)clientId ?? DBNull.Value),
                new SqlParameter("@Pat", (object)patientId ?? DBNull.Value), new SqlParameter("@Grp", groupId),
                new SqlParameter("@Pos", pos), new SqlParameter("@Inter", isInter),
                new SqlParameter("@Gstin", (object)gstin ?? DBNull.Value),
                new SqlParameter("@Tax", totalTaxable), new SqlParameter("@C", totalCgst),
                new SqlParameter("@S", totalSgst), new SqlParameter("@I", totalIgst),
                new SqlParameter("@Rnd", grand - exact), new SqlParameter("@Grand", grand),
                new SqlParameter("@Uid", userId));

            return (invNo, grand);
        }
    }
}