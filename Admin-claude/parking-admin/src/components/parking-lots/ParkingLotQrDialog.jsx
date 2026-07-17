import {
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Button,
  Stack,
  Typography,
} from "@mui/material";
import QRCode from "react-qr-code";

export default function ParkingLotQrDialog({ open, parkingLot, onClose }) {
  if (!parkingLot) return null;

  return (
    <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth>
      <DialogTitle>Generate QR Code</DialogTitle>

      <DialogContent>
        <Stack spacing={2} sx={{ mt: 1 }}>
          <Typography variant="h6">{parkingLot.name}</Typography>

          <Typography variant="body2" color="text.secondary">
            {parkingLot.location}
          </Typography>

          <QRCode
            value={JSON.stringify({
              v: 1,
              parkingLotId: parkingLot.id,
            })}
            size={220}
          />
        </Stack>
      </DialogContent>

      <DialogActions>
        <Button onClick={onClose}>Close</Button>
      </DialogActions>
    </Dialog>
  );
}
