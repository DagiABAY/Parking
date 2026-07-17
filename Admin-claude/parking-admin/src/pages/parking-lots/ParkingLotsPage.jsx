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
import AddRoundedIcon from "@mui/icons-material/AddRounded";
import SearchRoundedIcon from "@mui/icons-material/SearchRounded";
import LocalParkingRoundedIcon from "@mui/icons-material/LocalParkingRounded";
import { useParkingLots } from "../../hooks/useParkingLots";
import { useSnackbar } from "../../context/SnackbarContext";
import ParkingLotsTable from "../../components/parking-lots/ParkingLotsTable";
import ParkingLotFormDialog from "../../components/parking-lots/ParkingLotFormDialog";
import ConfirmDialog from "../../components/common/ConfirmDialog";
import EmptyState from "../../components/common/EmptyState";
import ParkingLotQrDialog from "../../components/parking-lots/ParkingLotQrDialog";
export default function ParkingLotsPage() {
  const { lots, isLoading, error, refetch, addLot, editLot, removeLot } =
    useParkingLots();
  const { notifySuccess, notifyError } = useSnackbar();

  const [searchTerm, setSearchTerm] = useState("");
  const [formOpen, setFormOpen] = useState(false);
  const [editingLot, setEditingLot] = useState(null);
  const [deleteTarget, setDeleteTarget] = useState(null);
  const [isDeleting, setIsDeleting] = useState(false);
  const [selectedLotForQr, setSelectedLotForQr] = useState(null);
  const filteredLots = useMemo(() => {
    const term = searchTerm.trim().toLowerCase();
    if (!term) return lots;
    return lots.filter(
      (lot) =>
        lot.name?.toLowerCase().includes(term) ||
        lot.code?.toLowerCase().includes(term) ||
        lot.location?.toLowerCase().includes(term),
    );
  }, [lots, searchTerm]);

  const openAddDialog = () => {
    setEditingLot(null);
    setFormOpen(true);
  };

  const openEditDialog = (lot) => {
    setEditingLot(lot);
    setFormOpen(true);
  };

  const handleFormSubmit = async (payload) => {
    if (editingLot) {
      await editLot(editingLot.id, payload);
      notifySuccess("Parking lot updated.");
    } else {
      await addLot(payload);
      notifySuccess("Parking lot added.");
    }
    setFormOpen(false);
  };

  const handleDeleteConfirm = async () => {
    setIsDeleting(true);
    try {
      await removeLot(deleteTarget.id);
      notifySuccess("Parking lot deleted.");
      setDeleteTarget(null);
    } catch (err) {
      notifyError(
        err.response?.data?.message || "Failed to delete parking lot.",
      );
    } finally {
      setIsDeleting(false);
    }
  };

  const showEmptyState = !isLoading && !error && filteredLots.length === 0;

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
            Parking Lots
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Manage the lots in your network and their pricing.
          </Typography>
        </Box>
        <Button
          startIcon={<AddRoundedIcon />}
          variant="contained"
          onClick={openAddDialog}
        >
          New Parking Lot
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
                ? "No parking lots match your search"
                : "No parking lots yet"
            }
            description={
              searchTerm
                ? "Try a different name, code or location."
                : "Add your first parking lot to start managing spaces and pricing."
            }
            action={
              !searchTerm && (
                <Button
                  startIcon={<AddRoundedIcon />}
                  variant="contained"
                  onClick={openAddDialog}
                >
                  New Parking Lot
                </Button>
              )
            }
          />
        ) : (
          !error && (
            <ParkingLotsTable
              lots={filteredLots}
              isLoading={isLoading}
              onEdit={openEditDialog}
              onDeleteRequest={setDeleteTarget}
              onGenerateQr={setSelectedLotForQr}
            />
          )
        )}
      </Card>

      <ParkingLotFormDialog
        open={formOpen}
        parkingLot={editingLot}
        onClose={() => setFormOpen(false)}
        onSubmit={handleFormSubmit}
      />

      <ConfirmDialog
        open={Boolean(deleteTarget)}
        title="Delete parking lot?"
        description={`This will permanently remove "${deleteTarget?.name}". This action cannot be undone.`}
        confirmLabel="Delete"
        destructive
        loading={isDeleting}
        onConfirm={handleDeleteConfirm}
        onClose={() => setDeleteTarget(null)}
      />
      <ParkingLotQrDialog
        open={Boolean(selectedLotForQr)}
        parkingLot={selectedLotForQr}
        onClose={() => setSelectedLotForQr(null)}
      />
    </Box>
  );
}
