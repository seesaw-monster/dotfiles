export const NotificationPlugin = async ({ $ }) => {
  return {
    event: async ({ event }) => {
      if (event.type === "session.idle") {
        await $`osascript -e 'display notification "Session completed!" with title "opencode"'`
        return
      }

      if (event.type === "permission.updated") {
        await $`osascript -e 'display notification "Permission required" with title "opencode"'`
      }
    },
  }
}
