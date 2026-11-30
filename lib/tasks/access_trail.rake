namespace :access_trail do
  desc "Remove trail entries older than AccessTrail.retention and write an entry saying how many were removed"
  task prune: :environment do
    puts AccessTrail.prune.detail
  end
end
