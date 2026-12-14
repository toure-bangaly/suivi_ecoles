class SessionsController < ApplicationController
  skip_before_action :require_login

  def new
  end

  def create
    membre = Membre.find_by(num: params[:num])

    if membre&.authenticate(params[:password])
      session[:membre_id] = membre.id
      redirect_to ecoles_path
    else
      flash.now[:alert] = "Numéro ou code incorrect"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to login_path
  end
end
