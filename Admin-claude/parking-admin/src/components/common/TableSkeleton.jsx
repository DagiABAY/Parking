import { Skeleton, TableCell, TableRow } from '@mui/material';

/**
 * Renders `rows` skeleton rows with `columns` cells each, for use inside
 * an existing <TableBody>. Kept generic (widths only, no domain
 * knowledge) so every module's table can reuse it.
 */
export default function TableSkeleton({ rows = 5, columns = 5 }) {
  return (
    <>
      {Array.from({ length: rows }).map((_, rowIndex) => (
        <TableRow key={rowIndex}>
          {Array.from({ length: columns }).map((__, colIndex) => (
            <TableCell key={colIndex}>
              <Skeleton variant="text" width={colIndex === columns - 1 ? '60%' : '80%'} />
            </TableCell>
          ))}
        </TableRow>
      ))}
    </>
  );
}
