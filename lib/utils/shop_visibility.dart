/// The legacy Studio sample store has a stable ID. Never match a seller
/// by display name, or assume that every estimated price is test data.
bool isStudioSampleStore(String? id) =>
    id?.toLowerCase() == '5b39f95f-7c5e-48e6-82fa-2fab5ab5a8fd';
