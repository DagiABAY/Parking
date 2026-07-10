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
import { useAuditLogs } from "../../hooks/useAuditLogs";
import SessionsTable from "../../components/sessions/SessionsTable";
import EmptyState from "../../components/common/EmptyState";
import RefreshRoundedIcon from "@mui/icons-material/RefreshRounded";
import AuditLogsTable from "../../components/audit-logs/AuditLogsTable";

export default function AuditLogsPage() {
  const { logs, isLoading, error, refetch } = useAuditLogs();

  const [searchTerm, setSearchTerm] = useState("");

  const filteredLogs = useMemo(() => {
    const term = searchTerm.trim().toLowerCase();
    if (!term) return logs ;
    return logs.filter(
      (log) =>
        log.fullName?.toLowerCase().includes(term) ||
        log.username?.toLowerCase().includes(term) ||
        log.action?.toLowerCase().includes(term) ||
        log.createdAt?.toLowerCase().includes(term) ||
        log.description?.toLowerCase().includes(term),
    );
  }, [logs, searchTerm]);

  const showEmptyState = !isLoading && !error && filteredLogs.length === 0;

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
            Auidt Logs
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Audit Log Details.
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
                ? "No logs found"
                : "No logs yet"
            }
            description={
              searchTerm
                ? "Try a different name, code or location."
                : "Add your first session to get started."
            }
          />
        ) : (
          !error && (
            <AuditLogsTable logs={filteredLogs} isLoading={isLoading} />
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
