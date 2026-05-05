U0 HTTPStatus()
{
  Print("\n=== HTTP Statistics ===\n");
  Print("Requests: %d\n", http_requests);
  Print("Bytes downloaded: %d\n", http_bytes_downloaded);
  Print("Errors: %d\n", http_errors);
  Print("Active clients: %d\n", http_client_count);
}
