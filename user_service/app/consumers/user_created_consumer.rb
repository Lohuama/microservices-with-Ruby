class UserCreatedConsumer < ApplicationConsumer
    def consume
        log_messages.each do |message|
            puts "Novo usuário criado: #{message.payload}"
        end
    end
end