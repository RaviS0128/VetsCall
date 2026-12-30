using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class OtcPosService
    {
        public void CompleteQuickSale(int clinicId, int itemId, decimal qty, string refDoc, int userId)
        {
            new FifoInventoryService().Dispense(clinicId, itemId, qty, refDoc, userId);
        }
    }
}