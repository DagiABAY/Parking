import { useMemo, useState } from "react";
import {
  Alert,
  Box,
  Button,
  Card,
  InputAdornment,
  Stack,
  TextField,
  Typography,
} from "@mui/material";
import SearchRoundedIcon from "@mui/icons-material/SearchRounded";
import LocalParkingRoundedIcon from "@mui/icons-material/LocalParkingRounded";
import { usePayments } from "../../hooks/usePayments";
import EmptyState from "../../components/common/EmptyState";
import RefreshRoundedIcon from "@mui/icons-material/RefreshRounded";
import PaymentsTable from "../../components/payments/PaymentsTable";

export default function PaymentsPage() {
  const { payments, isLoading, error, refetch } = usePayments();

  const [searchTerm, setSearchTerm] = useState("");

  const filteredPayemnts = useMemo(() => {
    const term = searchTerm.trim().toLowerCase();
    if (!term) return payments;
    return payments.filter(
      (payment) =>
        payment.plateNumber?.toLowerCase().includes(term) ||
        payment.parkingLotName?.toLowerCase().includes(term) ||
        payment.amount?.toLowerCase().includes(term) ||
        payment.paidAt?.toLowerCase().includes(term),
    );
  }, [payments, searchTerm]);

  const showEmptyState = !isLoading && !error && filteredPayemnts.length === 0;

  return (
    <Box>
      <Stack
        direction={{ xs: "column", sm: "row" }}
        justifyContent="space-between"
        alignItems={{ sm: "center" }}
        spacing={2}
        sx={{ mb: 3 }}
      >
        <Box>
          <Typography variant="h4" sx={{ mb: 0.5 }}>
            Payments
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Review payments and their details.
          </Typography>
        </Box>
        <Button
          startIcon={<RefreshRoundedIcon />}
          onClick={refetch}
          disabled={isLoading}
          variant="outlined"
          size="small"
        >
          Refresh
        </Button>
      </Stack>

      <Card variant="outlined">
        <Box sx={{ p: 2.5, borderBottom: "1px solid", borderColor: "divider" }}>
          <TextField
            placeholder="Search by name, code or location…"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            size="small"
            sx={{ width: { xs: "100%", sm: 320 } }}
            InputProps={{
              startAdornment: (
                <InputAdornment position="start">
                  <SearchRoundedIcon
                    fontSize="small"
                    sx={{ color: "text.secondary" }}
                  />
                </InputAdornment>
              ),
            }}
          />
        </Box>

        {error && (
          <Alert
            severity="error"
            sx={{ m: 2.5 }}
            action={
              <Button color="inherit" size="small" onClick={refetch}>
                Retry
              </Button>
            }
          >
            {error}
          </Alert>
        )}

        {showEmptyState ? (
          <EmptyState
            icon={LocalParkingRoundedIcon}
            title={
              searchTerm
                ? "No payments found"
                : "No payments yet"
            }
            description={
              searchTerm
                ? "Try a different name, code or location."
                : "Add your first payments to get started."
            }
          />
        ) : (
          !error && (
            <PaymentsTable payments={filteredPayemnts} isLoading={isLoading} />
          )
        )}
      </Card>

      {/* <ParkingLotFormDialog
        open={formOpen}
        parkingLot={editingLot}
        onClose={() => setFormOpen(false)}
        onSubmit={handleFormSubmit}
      /> */}

      {/* <ConfirmDialog
        open={Boolean(deleteTarget)}
        title="Delete parking lot?"
        description={`This will permanently remove "${deleteTarget?.name}". This action cannot be undone.`}
        confirmLabel="Delete"
        destructive
        loading={isDeleting}
        onConfirm={handleDeleteConfirm}
        onClose={() => setDeleteTarget(null)}
      /> */}
    </Box>
  );
}
