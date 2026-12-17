/// Why a deck name can or cannot be used. Mirrors the only rule
/// `DeckRepository.create` enforces: the trimmed name must not be empty.
enum DeckNameValidation { valid, empty }
