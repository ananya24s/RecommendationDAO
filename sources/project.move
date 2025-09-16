module MyModule::RecommendationDAO {
    use aptos_framework::signer;
    use std::string::String;
    use std::vector;
    
    /// Struct representing a peer's strengths and recommendations
    struct PeerProfile has store, key {
        strengths: vector<String>,     // List of verified strengths
        recommendation_count: u64,     // Number of recommendations received
        recommenders: vector<address>, // Addresses of users who recommended
    }
    
    /// Struct representing a recommendation given by one peer to another
    struct Recommendation has store {
        recommender: address,    // Who gave the recommendation
        strength: String,        // The strength being recommended
        timestamp: u64,          // When the recommendation was made
    }
    
    /// Function to initialize a peer profile for storing strengths and recommendations
    public fun initialize_profile(user: &signer) {
        let profile = PeerProfile {
            strengths: vector::empty<String>(),
            recommendation_count: 0,
            recommenders: vector::empty<address>(),
        };
        move_to(user, profile);
    }
    
    /// Function to recommend a peer's strength on-chain
    public fun recommend_peer_strength(
        recommender: &signer, 
        peer_address: address, 
        strength: String
    ) acquires PeerProfile {
        let recommender_addr = signer::address_of(recommender);
        let peer_profile = borrow_global_mut<PeerProfile>(peer_address);
        
        // Check if this recommender has already recommended this peer
        let i = 0;
        let len = vector::length(&peer_profile.recommenders);
        let already_recommended = false;
        
        while (i < len) {
            if (*vector::borrow(&peer_profile.recommenders, i) == recommender_addr) {
                already_recommended = true;
                break
            };
            i = i + 1;
        };
        
        // Only allow one recommendation per recommender
        assert!(!already_recommended, 1);
        
        // Add the strength to the peer's profile
        vector::push_back(&mut peer_profile.strengths, strength);
        vector::push_back(&mut peer_profile.recommenders, recommender_addr);
        peer_profile.recommendation_count = peer_profile.recommendation_count + 1;
    }
}