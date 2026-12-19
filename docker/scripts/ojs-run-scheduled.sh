#!/bin/sh
# ojs-run-scheduled — executa tarefas agendadas do OJS (chamado pelo cron)
set -e

echo ">>> ojs-run-scheduled: executando tarefas agendadas..."
php /var/www/html/tools/runScheduledTasks.php || true

echo ">>> ojs-run-scheduled: concluído."
